import json, sys, urllib.request, datetime, concurrent.futures as cf
lock = json.load(open(sys.argv[1]))
now = datetime.datetime.now(datetime.timezone.utc)
items = sorted({(k.split("node_modules/")[-1], v["version"]) for k, v in lock["packages"].items() if k})
def age(item):
    name, ver = item
    url = "https://registry.npmjs.org/" + name.replace("/", "%2F")
    with urllib.request.urlopen(url, timeout=60) as r:
        t = json.load(r)["time"][ver]
    d = datetime.datetime.fromisoformat(t.replace("Z", "+00:00"))
    return name, ver, t, (now - d).total_seconds() / 86400
with cf.ThreadPoolExecutor(8) as ex:
    res = list(ex.map(age, items))
res.sort(key=lambda x: x[3])
fresh = [r for r in res if r[3] < 14]
print(f"geprueft={len(res)} zu_frisch={len(fresh)} juengstes={res[0][0]}@{res[0][1]} ({res[0][3]:.2f} Tage, {res[0][2]})")
for r in res[:5]: print(f"  {r[0]}@{r[1]}  {r[3]:.2f} Tage")
json.dump([{"paket": n, "version": v, "veroeffentlicht": t, "alter_tage": round(a, 2)} for n, v, t, a in res], open(sys.argv[2], "w"), indent=1, ensure_ascii=False)
sys.exit(1 if fresh else 0)
