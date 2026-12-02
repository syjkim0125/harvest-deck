"""Collect reproducible web smoke metrics; enforce deterministic budgets.

Timings are warnings (shared CI runners vary). No synthetic device FPS claim.
Run from game/ after successful browser checks.
"""
import json
import os
import pathlib
import statistics
import sys
import gzip

ROOT = pathlib.Path("build")
WEB = ROOT / "web"
OUT = ROOT / "performance"
OUT.mkdir(parents=True, exist_ok=True)
def read(path):
    return json.loads(path.read_text(encoding="utf-8"))
def require(condition, message):
    if not condition:
        failures.append(message)
def annotate(level, message):
    print(f"::{level}::{message}")
def size(path):
    return path.stat().st_size
failures, warnings = [], []
titles = read(ROOT / "title-hq-qa/metrics.json")
opening = read(ROOT / "opening-qa/diagnostics.json")
names = {"desktop", "retina", "4k", "mobile", "mobile-fallback"}
require({r["name"] for r in titles} == names and len(titles) == 5, "all five title profiles required")
scenes = opening["metrics"]
require([s["scene"] for s in scenes] == list(range(1, 7)), "all six opening scenes required")
for s in scenes:
    require(1 <= s["textures"] <= 2 and 0 <= s["jobs"] <= 2, f"opening scene {s['scene']} exceeds retention budget")
require(not opening["errors"], "opening browser reported errors")
pcks = list(WEB.glob("*.pck"))
wasm = list(WEB.glob("*.wasm"))
require(len(pcks) == len(wasm) == 1, "expected one PCK and one WASM")
pck_bytes = sum(map(size,pcks))
require(0 < pck_bytes < 16_000_000, "PCK exceeds existing 16 MB budget")
plates = sorted((WEB / "opening").glob("op-*.webp"))
require([p.name for p in plates] == [f"op-{n:02}.webp" for n in range(1,7)], "missing opening plate")
plate_bytes = sum(map(size,plates))
require(0 < plate_bytes <= 15_000_000, "opening lossless delivery exceeds 15 MB budget")
# Separate stored files from actual HTTP bytes. gzip is an estimate, not a network measurement.
core = [p for p in WEB.iterdir() if p.is_file() and p.suffix in (".html",".js",".wasm",".pck")]
core_bytes = sum(map(size,core))
gzip_estimate = sum(len(gzip.compress(p.read_bytes(),compresslevel=6,mtime=0)) for p in core)
def totals(items):
    if not items:
        return None
    return {k:sum(r.get(k,0) for r in items) for k in ("transfer","encoded","decoded")}
profiles={}
for r in titles:
    profiles[r["name"]] = {k:r.get(k) for k in ("first_ms","settled_ms","width","height","dpr","profile","fpsCap","cadence")}
    profiles[r["name"]]["first_resources"] = totals(r.get("firstResources",[]))
    profiles[r["name"]]["settled_resources"] = totals(r.get("settledResources",[]))
    if not r.get("cadence",{}).get("samples"):
        warnings.append(f"{r['name']}: no browser cadence samples")
    if not profiles[r["name"]]["first_resources"]:
        warnings.append(f"{r['name']}: first resource timing unavailable")
report = {"schema":1,"commit":os.getenv("GITHUB_SHA","local"),"run":os.getenv("GITHUB_RUN_ID","local"),
          "environment":{"runner":os.getenv("RUNNER_OS","local"),"arch":os.getenv("RUNNER_ARCH","local"),"browser":"Playwright 1.56.1 Chromium software WebGL","network":"local HTTP, fresh browser contexts"},
          "files":{"pck_bytes":pck_bytes,"wasm_bytes":sum(map(size,wasm)),"core_bytes":core_bytes,
                   "core_gzip_estimate_bytes":gzip_estimate,"opening_bytes":plate_bytes},
          "profiles":profiles,"opening":{"scenes":scenes,"resources":totals(opening.get("resources",[]))}}
baseline_path = ROOT / "perf-baseline.json"
if baseline_path.exists():
    previous = read(baseline_path)
    if previous.get("schema")==report["schema"] and previous.get("environment")==report["environment"]:
        report["baseline_commit"]=previous.get("commit")
        def compare(label,old,new,ratio,margin):
            if isinstance(old,(int,float)) and isinstance(new,(int,float)) and old>0 and new>old*ratio+margin:
                warnings.append(f"{label}: {old:.1f} -> {new:.1f}")
        for name,p in profiles.items():
            old=previous.get("profiles",{}).get(name,{})
            for key in ("first_ms","settled_ms"):
                compare(f"{name} {key}",old.get(key),p.get(key),1.25,300)
            compare(f"{name} browser p95 ms",(old.get("cadence") or {}).get("p95_ms"),(p.get("cadence") or {}).get("p95_ms"),1.30,5)
        for key,value in report["files"].items():
            compare(key,previous.get("files",{}).get(key),value,1.15,250_000)
    else:
        warnings.append("baseline environment differs; comparison skipped")
else:
    print("No compatible prior green baseline: recording first reference")
report["warnings"]=warnings
report["failures"]=failures
(OUT/"report.json").write_text(json.dumps(report,indent=2)+"\n")
lines=["## Web performance smoke",f"Commit: `{report['commit']}`","",
       f"PCK: {pck_bytes/1e6:.2f} MB | Core stored: {core_bytes/1e6:.2f} MB | Opening: {plate_bytes/1e6:.2f} MB",
       "", "| Profile | First title ms | Settled ms | Browser p95 ms |","|---|---:|---:|---:|"]
for name,p in profiles.items():
    cadence=(p.get("cadence") or {}).get("p95_ms")
    lines.append(f"| {name} | {p['first_ms']} | {p['settled_ms']} | {cadence:.1f} |" if cadence is not None else f"| {name} | {p['first_ms']} | {p['settled_ms']} | n/a |")
lines += ["","Browser cadence is not engine FPS or physical mobile thermal data."]
if warnings or failures:
    lines += ["","### Alerts"]+["- "+x for x in warnings+failures]
summary="\n".join(lines)+"\n"
(OUT/"summary.md").write_text(summary)
if os.getenv("GITHUB_STEP_SUMMARY"):
    with open(os.environ["GITHUB_STEP_SUMMARY"],"a",encoding="utf-8") as f: f.write(summary)
for w in warnings: annotate("warning",w)
for e in failures: annotate("error",e)
print(summary)
if failures: sys.exit(1)
# Only fully successful browser + budget checks replace the candidate baseline.
baseline_path.write_text(json.dumps(report,indent=2)+"\n")
