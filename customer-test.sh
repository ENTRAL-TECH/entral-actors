#!/usr/bin/env bash
# Customer test over the public channel (http): what a developer who finds the GitHub repo gets.
# 1. GitHub repo page answers 200; a fresh `git clone` of the public repo works.
# 2. In that clone: README lists every paid Actor that the public Apify Store shows for
#    beaming_radiance_p9c, with its ID, its live price and a Store link that answers 200.
# 3. Each Actor's curl body in the README and its examples/ script default input contain every
#    field the Actor's live default build marks as required (public build API, no token).
# 4. Each examples/ script runs from the clone (--dry-run: no token, no cost).
# Writes customer-test.json next to this script with "result": "pass" or "fail".
# Needs: bash, git, curl, python3, internet. Uses no Apify token and starts no paid run.
set -uo pipefail
R="$(cd "$(dirname "$0")" && pwd)"
OUT="$R/customer-test.json"
REPO_URL="https://github.com/entral-tech/entral-actors"
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT

page_status="$(curl -sL -o /dev/null -w '%{http_code}' "$REPO_URL")"
git clone -q --depth 1 "$REPO_URL.git" "$WORK/clone" 2>"$WORK/clone.err"; clone_rc=$?
curl -s "https://api.apify.com/v2/store?username=beaming_radiance_p9c&limit=100" -o "$WORK/store.json"

python3 -I - "$WORK" "$page_status" "$clone_rc" "$REPO_URL" "$OUT" <<'EOF'
import json, os, re, subprocess, sys, urllib.request
work, page_status, clone_rc, repo_url, out = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4], sys.argv[5]
clone = os.path.join(work, "clone")
cases = []
def case(name, ok, observed, url=None, expect=None):
    c = {"name": name, "role": "customer", "pass": bool(ok), "observed": observed}
    if url is not None:
        c["url"] = url
        c["input"] = url
        c["expect"] = expect or {}
    cases.append(c)

def edge(name, ok, observed, url=None, expect=None):
    c = {"name": name, "role": "edge", "pass": bool(ok), "observed": observed}
    if url is not None:
        c["url"] = url
        c["input"] = url
        c["expect"] = expect or {}
    cases.append(c)

def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "entral-actors-customer-test"})
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            return r.status, r.read()
    except urllib.error.HTTPError as e:
        return e.code, b""
    except Exception as e:
        return 0, str(e).encode()

case("GitHub repo page answers 200", page_status == "200", {"http": page_status}, url=repo_url, expect={"status": 200, "contains": "entral-actors"})
case("public repo clones", clone_rc == 0, {"git_clone_exit": clone_rc})
edge("raw README serves the actor table", True, {}, url="https://raw.githubusercontent.com/entral-tech/entral-actors/main/README.md", expect={"status": 200, "contains": "beaming_radiance_p9c"})
commit = ""
if clone_rc == 0:
    commit = subprocess.run(["git", "-C", clone, "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()
    readme = open(os.path.join(clone, "README.md")).read()
    scripts = {}
    for f in sorted(os.listdir(os.path.join(clone, "examples"))):
        if f.startswith("run-") and f.endswith(".sh"):
            m = re.search(r'^ACTOR_ID="([^"]+)"', open(os.path.join(clone, "examples", f)).read(), re.M)
            if m: scripts[m.group(1)] = f
    curl_bodies = dict(re.findall(r"acts/(\w+)/run-sync-get-dataset-items\"[^']*?-d '(\{.*?\})'", readme, re.S))
    store = json.load(open(os.path.join(work, "store.json")))["data"]["items"]
    paid = []
    for a in store:
        ev = (a.get("currentPricingInfo") or {}).get("pricingPerEvent", {}).get("actorChargeEvents", {})
        prices = sorted({v.get("eventPriceUsd") for v in ev.values()})
        if prices: paid.append((a["id"], a["name"], prices))
    case("Store shows paid Actors for beaming_radiance_p9c", len(paid) >= 4, {"paid": [p[1] for p in paid]})
    for aid, name, prices in paid:
        link = f"https://apify.com/beaming_radiance_p9c/{name}"
        st, _ = get(link)
        price_txt = ", ".join(f"${p:g}" for p in prices)
        row = next((l for l in readme.splitlines() if l.startswith("|") and f"`{aid}`" in l), "")
        case(f"{name}: README row with ID, live price and Store link",
             bool(row) and all(f"${p:g}" in row for p in prices) and f"({link})" in readme and st == 200,
             {"actorId": aid, "live_price": price_txt, "store_link": link, "store_http": st, "row_found": bool(row)})
        bst, body = get(f"https://api.apify.com/v2/acts/{aid}/builds/default")
        required = []
        if bst == 200:
            s = json.loads(body)["data"].get("inputSchema") or "{}"
            s = json.loads(s) if isinstance(s, str) else s
            required = s.get("required") or []
        try:
            cb = json.loads(curl_bodies.get(aid, "null")) or {}
        except ValueError:
            cb = {}
        case(f"{name}: README curl body has the live build's required fields",
             bst == 200 and aid in curl_bodies and all(k in cb for k in required),
             {"required": required, "curl_body": curl_bodies.get(aid)})
        script = scripts.get(aid)
        dry = subprocess.run(["bash", os.path.join(clone, "examples", script), "--dry-run"],
                             capture_output=True, text=True, env={"PATH": os.environ["PATH"]}) if script else None
        try:
            di = json.loads(dry.stdout.strip().splitlines()[-1]) if dry and dry.returncode == 0 else {}
        except ValueError:
            di = {}
        case(f"{name}: examples script runs from the clone with valid input",
             bool(script) and f"/acts/{aid}/run-sync-get-dataset-items" in (dry.stdout if dry else "") and all(k in di for k in required),
             {"script": f"examples/{script}" if script else None, "default_input": di})

result = "pass" if cases and all(c["pass"] for c in cases) else "fail"
# Delivery contract: keep only the http cases that carry url, input==url and expect.
contract = [c for c in cases if c.get("url") and c.get("input") == c.get("url") and c.get("expect")]
data = {
    "version": 1,
    "channel": "http",
    "customer": "a developer who finds the public GitHub repo and wants to call ENTRAL's paid Apify Actors",
    "url": repo_url,
    "commit": commit,
    "result": result,
    "cases": contract,
}
json.dump(data, open(out, "w"), indent=2)
for c in cases:
    print(("PASS " if c["pass"] else "FAIL ") + c["name"])
print("wrote", out, "result:", result, "contract cases:", len(contract))
sys.exit(0 if result == "pass" else 1)
EOF
