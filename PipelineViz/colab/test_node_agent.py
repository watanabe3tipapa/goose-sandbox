#!/usr/bin/env python3
"""Smoke tests for node_agent.py. Run: python3 PipelineViz/colab/test_node_agent.py"""

import importlib.util
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]

spec = importlib.util.spec_from_file_location("node_agent", HERE / "node_agent.py")
node_agent = importlib.util.module_from_spec(spec)
spec.loader.exec_module(node_agent)


def flat_keys(obj):
    keys = set()
    if isinstance(obj, dict):
        for k, v in obj.items():
            keys.add(k)
            keys |= flat_keys(v)
    elif isinstance(obj, list):
        for v in obj:
            keys |= flat_keys(v)
    return keys


class NodeAgentTest(unittest.TestCase):
    def test_inventory_is_share_safe(self):
        inv = node_agent.collect_inventory()
        for key in ("platform", "machine", "python", "cpu_count_logical", "tools", "gpu"):
            self.assertIn(key, inv)
        leaked = flat_keys(inv) & {"hostname", "public_ip", "env", "environ", "ip"}
        self.assertEqual(leaked, set(), f"inventory leaks identifying keys: {leaked}")

    def test_missing_goose_still_writes_report(self):
        with tempfile.TemporaryDirectory() as td:
            out = Path(td) / "report.json"
            r = subprocess.run(
                [
                    sys.executable,
                    str(HERE / "node_agent.py"),
                    "--repo", str(REPO),
                    "--goose", "/nonexistent/goose",
                    "--out", str(out),
                ],
                text=True,
                capture_output=True,
            )
            self.assertNotEqual(r.returncode, 0)
            self.assertTrue(out.exists())
            report = json.loads(out.read_text())
            self.assertEqual(report["workload"]["kind"], "goose-etl")
            self.assertEqual(report["workload"]["status"], "goose-missing")
            self.assertFalse(report["workload"]["ok"])
            self.assertIn("node_id", report["agent"])
            self.assertGreaterEqual(int(report["agent"]["version"].split(".")[0]), 0)


if __name__ == "__main__":
    unittest.main(verbosity=2)
