#!/usr/bin/env python3
"""Cypher against SQL on one graph file: each query of queries/ run as
Cypher by cypher-rs, and as SQL by sqlite-rs (the same db-core engine) and
sqlite3.

The sides must print the output sqlite3 prints before they are timed; a side
that fails a query is listed as failed and the others are still timed. Each
query then runs in --rounds rounds of --runs timed runs per side, the order
of the sides rotating every round. A run is one process: open the file,
compile, execute, print.

Results land in results/ab_<nodes>_<timestamp>/ (gitignored), with the
table in report.md.
"""

import argparse
import json
import shlex
import statistics
import subprocess
import sys
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SIDES = ("cypher", "sqlite-rs", "sqlite3")


def output(command):
    done = subprocess.run(command, capture_output=True, text=True)
    if done.returncode:
        sys.exit(f"error: {shlex.join(command)}\n{done.stderr}")
    return done.stdout


def attempt(command):
    """The output of a side's query, or None and why it failed."""
    done = subprocess.run(command, capture_output=True, text=True)
    if done.returncode:
        return None, done.stderr.strip().splitlines()[-1]
    return done.stdout, None


def walls(result):
    """Wall-clock seconds of one hyperfine result, 1.x or 2.x JSON."""
    if "times" in result:
        return result["command"], result["times"]
    return result["name"], [m["time_wall_clock"]["value"] for m in result["measurements"]]


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--cypher-rs", required=True)
    p.add_argument("--sqlite-rs", required=True)
    p.add_argument("--db", required=True)
    p.add_argument("--nodes", type=int, required=True)
    p.add_argument("--only", default="")
    p.add_argument("--rounds", type=int, default=3)
    p.add_argument("--runs", type=int, default=10)
    args = p.parse_args()

    out = ROOT / "results" / f"ab_{args.nodes}_{datetime.now():%Y%m%d_%H%M%S}"
    out.mkdir(parents=True)
    versions = [output([b, "--version"]).strip() for b in (args.cypher_rs, args.sqlite_rs)]
    versions.append("sqlite3 " + output(["sqlite3", "--version"]).split()[0])
    edges = output(["sqlite3", args.db, "SELECT COUNT(*) FROM edge"]).strip()

    queries = sorted((ROOT / "queries").glob("*.cypher"))
    queries = [q for q in queries if not args.only or q.stem == args.only]
    if not queries:
        sys.exit(f"error: no query named {args.only}")

    table, problems = [], []
    for path in queries:
        name = path.stem
        print(f"=== {name}", file=sys.stderr, flush=True)
        cypher = " ".join(path.read_text().split())
        sql = " ".join(path.with_suffix(".sql").read_text().split())
        commands = {
            "cypher": [args.cypher_rs, "--mode", "list", args.db, cypher],
            "sqlite-rs": [args.sqlite_rs, "query", args.db, sql],
            "sqlite3": ["sqlite3", "-batch", "-init", "/dev/null", args.db, sql],
        }
        printed, running = {"sqlite3": output(commands["sqlite3"])}, ["sqlite3"]
        cell = {}
        for side in SIDES[:-1]:
            text, error = attempt(commands[side])
            if error:
                cell[side] = "failed"
                problems.append(f"{name}: {side} failed: {error}")
            elif text != printed["sqlite3"]:
                cell[side] = "differs"
                problems.append(f"{name}: {side} differs from sqlite3")
                (out / f"{name}_{side}.out").write_text(text)
                (out / f"{name}_sqlite3.out").write_text(printed["sqlite3"])
            else:
                running.append(side)
        running.sort(key=SIDES.index)
        rows = len(printed["sqlite3"].splitlines())

        times = {side: [] for side in running}
        for n in range(args.rounds):
            command = ["hyperfine", "-N", "--style", "none", "--warmup", "2", "--runs", str(args.runs)]
            export = out / f"{name}_round{n + 1}.json"
            command += ["--export-json", str(export)]
            for side in running[n % len(running):] + running[: n % len(running)]:
                command += ["-n", side, shlex.join(commands[side])]
            output(command)
            for result in json.loads(export.read_text())["results"]:
                side, values = walls(result)
                times[side].extend(values)
        ms = {side: statistics.median(v) * 1000 for side, v in times.items()}
        cell.update({side: f"{value:.1f} ms" for side, value in ms.items()})
        ratios = [
            f"{ms['cypher'] / ms[s]:.2f}x" if "cypher" in ms and s in ms else "-"
            for s in ("sqlite-rs", "sqlite3")
        ]
        table.append(f"| {name} | {rows} | " + " | ".join([cell[s] for s in SIDES] + ratios) + " |")

    report = "\n".join(
        [f"# Cypher vs SQL: {args.nodes} nodes, {edges} edges", ""]
        + [f"- {v}" for v in versions]
        + [f"- median of {args.rounds} rounds x {args.runs} runs", ""]
        + ["| query | rows | cypher-rs | sqlite-rs | sqlite3 | cypher / sqlite-rs | cypher / sqlite3 |",
           "|---|---|---|---|---|---|---|"]
        + table
        + ([""] + [f"- {line}" for line in problems] if problems else [])
    ) + "\n"
    (out / "report.md").write_text(report)
    print(report)
    print(f"written to {out}/report.md", file=sys.stderr)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
