#!/usr/bin/env python3
"""Edge node agent (prototype).

Runs on a single node (a Colab runtime, a local machine, or any VM):
collects a share-safe inventory of the node, runs the Pipeline Viz
Goose ETL workload when a Goose compiler is available, and writes one
JSON report combining both.

The report intentionally excludes hostnames, IP addresses, full
paths, environment values, and other identifying details, so it can
be shared or collected by a future management plane.

Usage:
  python3 node_agent.py [--repo ROOT] [--goose PATH]
                        [--input CSV] [--out REPORT.json]
                        [--name edge-node-1]

Exit code is 0 only when the workload ran successfully; a report is
still written when Goose is missing or the workload fails.

Boundary: technically a VM can be inventoried, run Goose, and report
back like this, which is the core of an edge-platform node agent.
Do not deploy fleets of these on free Colab managed runtimes as
distributed workers or web services; Colab's terms prohibit that.
Run the same agent on machines you control for any real deployment.
"""

import argparse
import json
import os
import platform
import shutil
import subprocess
import sys
import uuid
from datetime import datetime, timezone
from pathlib import Path

AGENT_VERSION = "0.1.0"
TOOLS = ["gcc", "clang", "cc", "cmake", "git", "python3", "node", "goose", "nvidia-smi"]


def _first_line(cmd):
    try:
        r = subprocess.run(cmd, text=True, capture_output=True, timeout=15)
    except (FileNotFoundError, subprocess.TimeoutExpired, OSError):
        return None
    lines = (r.stdout or r.stderr).strip().splitlines()
    return lines[0][:200] if lines else None


def _run(cmd, timeout=120, env=None, cwd=None):
    try:
        r = subprocess.run(
            cmd, text=True, capture_output=True, timeout=timeout, env=env, cwd=cwd
        )
    except (FileNotFoundError, subprocess.TimeoutExpired, OSError) as e:
        return {"ok": False, "returncode": None, "stdout_tail": "", "error": str(e)}
    return {
        "ok": r.returncode == 0,
        "returncode": r.returncode,
        "stdout_tail": (r.stdout or "").strip()[-500:],
        "stderr_tail": (r.stderr or "").strip()[-500:],
    }


def collect_inventory(goose_bin=None):
    """Share-safe inventory: no hostnames, IPs, env values, or full paths."""
    tools = {}
    for tool in TOOLS:
        path = shutil.which(tool)
        tools[tool] = {
            "present": bool(path),
            "version": _first_line([path, "--version"]) if path else None,
        }
    if goose_bin:
        tools["goose"] = {
            "present": Path(goose_bin).exists(),
            "version": _first_line([str(goose_bin), "version"])
            if Path(goose_bin).exists()
            else None,
        }

    gpu = {"nvidia_smi_present": bool(shutil.which("nvidia-smi")), "devices": []}
    if gpu["nvidia_smi_present"]:
        try:
            r = subprocess.run(
                ["nvidia-smi", "-L"], text=True, capture_output=True, timeout=15
            )
            gpu["devices"] = [
                line.strip()[:200] for line in (r.stdout or "").splitlines() if line.strip()
            ][:8]
        except (FileNotFoundError, subprocess.TimeoutExpired, OSError):
            pass

    return {
        "platform": platform.platform(),
        "machine": platform.machine(),
        "python": sys.version.split()[0],
        "cpu_count_logical": os.cpu_count(),
        "kernel": _first_line(["uname", "-r"]),
        "os_release_present": Path("/etc/os-release").exists(),
        "proc_cpuinfo_present": Path("/proc/cpuinfo").exists(),
        "tools": tools,
        "gpu": gpu,
    }


def run_workload(repo, goose_bin, input_csv):
    repo = Path(repo)
    src_main = repo / "PipelineViz" / "src" / "main.goose"
    workload = {
        "kind": "goose-etl",
        "status": "src-missing",
        "ok": False,
        "input": Path(input_csv).name if input_csv else None,
    }
    if not src_main.exists():
        workload["detail"] = f"Goose source not under repo: {src_main}"
        return workload

    goose = str(goose_bin) if goose_bin else shutil.which("goose")
    workload["goose_present"] = bool(goose)
    if not goose or not Path(goose).exists():
        workload["status"] = "goose-missing"
        workload["detail"] = "Goose compiler not found; inventory only."
        return workload
    workload["goose_version"] = _first_line([goose, "version"])

    in_path = Path(input_csv) if input_csv else repo / "PipelineViz" / "src" / "sample.csv"
    workload["input"] = in_path.name
    metrics_path = repo / "PipelineViz" / "out" / "edge-metrics.json"
    metrics_path.parent.mkdir(parents=True, exist_ok=True)
    # Run from the repo root with relative paths so the report does not
    # embed absolute local paths in captured output.
    in_arg = str(in_path)
    if not Path(in_arg).is_absolute():
        pass
    elif in_path.is_relative_to(repo):
        in_arg = str(in_path.relative_to(repo))
    run = _run(
        [goose, "run", "PipelineViz/src/main.goose", "--", "--in", in_arg,
         "--out", "PipelineViz/out/edge-metrics.json"],
        cwd=str(repo),
    )
    workload["build"] = run
    if not run["ok"]:
        workload["status"] = "workload-failed"
        return workload

    verify_script = repo / "scripts" / "verify.sh"
    if verify_script.exists() and shutil.which("node"):
        workload["verify"] = _run(
            ["bash", "scripts/verify.sh", "PipelineViz/out/edge-metrics.json"],
            timeout=60, cwd=str(repo),
        )
    else:
        workload["verify"] = {"ok": None, "detail": "skipped (node or verify.sh unavailable)"}

    try:
        doc = json.loads(metrics_path.read_text())
    except (OSError, json.JSONDecodeError) as e:
        workload["status"] = "workload-failed"
        workload["detail"] = f"metrics.json unreadable: {e}"
        return workload

    workload["metrics"] = {
        "pipeline": doc.get("pipeline"),
        "source": doc.get("source"),
        "timestamp": doc.get("timestamp"),
        "steps": [
            {
                "step_id": s.get("step_id"),
                "records_in": s.get("records_in"),
                "records_out": s.get("records_out"),
                "status": s.get("status"),
            }
            for s in doc.get("steps", [])
        ],
        "quarantine_records_in": (doc.get("quarantine") or {}).get("records_in"),
        "errors_count": len(doc.get("errors", [])),
        "errors_total": sum(
            e.get("count", 0) for e in doc.get("errors", []) if isinstance(e.get("count"), int)
        ),
    }
    workload["status"] = "ok"
    workload["ok"] = doc.get("source") == "goose"
    return workload


def build_report(repo=".", goose_bin=None, input_csv=None, name="edge-node-1"):
    workload = run_workload(repo, goose_bin, input_csv)
    return {
        "agent": {
            "name": name,
            "version": AGENT_VERSION,
            # Ephemeral per-report id; not a persistent device identity.
            "node_id": "node-" + uuid.uuid4().hex[:8],
            "generated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        },
        "node": collect_inventory(goose_bin),
        "workload": workload,
    }


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", default=".", help="repository root (default: cwd)")
    parser.add_argument("--goose", default=None, help="path to the Goose compiler")
    parser.add_argument("--input", default=None, help="input CSV (default: PipelineViz/src/sample.csv)")
    parser.add_argument("--out", default=None, help="report path (default: <repo>/PipelineViz/out/node-report.json)")
    parser.add_argument("--name", default="edge-node-1", help="agent name in the report")
    args = parser.parse_args(argv)

    repo = Path(args.repo).resolve()
    out = Path(args.out) if args.out else repo / "PipelineViz" / "out" / "node-report.json"
    out.parent.mkdir(parents=True, exist_ok=True)

    report = build_report(repo=repo, goose_bin=args.goose, input_csv=args.input, name=args.name)
    out.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n")

    w = report["workload"]
    print(f"agent: {report['agent']['name']} ({report['agent']['node_id']})")
    print(f"node: {report['node']['platform']} / {report['node']['machine']} / python {report['node']['python']}")
    print(f"workload: {w['kind']} status={w['status']} ok={w['ok']}")
    if w.get("metrics"):
        m = w["metrics"]
        steps = ", ".join(
            f"{s['step_id']} {s['records_in']}->{s['records_out']}" for s in m["steps"]
        )
        print(f"metrics: {m['pipeline']} ({m['source']}) steps: {steps}")
        print(f"quarantine: {m['quarantine_records_in']}, errors: {m['errors_count']}")
    print(f"wrote: {out}")
    return 0 if w.get("ok") else 1


if __name__ == "__main__":
    raise SystemExit(main())
