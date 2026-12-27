# cypher-rs performance: Cypher against SQL

What does asking in Cypher cost, against asking the same thing in SQL, on the
same graph file? Three sides run each query:

- `cypher-rs`: Cypher, compiled straight to db-core Row VM opcodes;
- `sqlite-rs`: SQL on the same db-core engine, so the difference with
  `cypher-rs` is the two compilers;
- `sqlite3`: SQL, the reference for both the output and the speed.

```bash
make ab                    # 100,000 nodes; builds the graph on the first run
make ab NODES=10000 ONLY=07-triangles
make data NODES=120        # only the graph: these rows are graph-sim's seed
```

It needs `sqlite3` and `hyperfine` on `PATH`; `cypher-rs` and `sqlite-rs` are
built from the t-rust-db/tools checkout by `lib/tool.sh`.

## Graph and queries

`generate.sh` scales [examples/graph-sim](https://github.com/t-rust-db/examples/tree/main/graph-sim)
from 120 nodes to `NODES`: half a chain with shortcuts, a third a 3-ary tree,
the rest a ring with chords. The tables are `cypher-rs .schema init`'s.

`queries/` holds each query twice, `.cypher` and `.sql`. 01 to 10 are
graph-sim's (its 11 needs `OPTIONAL MATCH` and `WITH`, which cypher-rs lacks).
11 starts from a node by `name`: cypher-rs has no planner, so it scans `node`
where SQL can use the unique index.

## Reading the result

A side's output must equal sqlite3's before it is timed; a side that fails a
query is listed as `failed`, with its error under the table, and `make ab`
exits non-zero. One timed run is one process: open, compile, execute, print.
On a small graph that start-up is most of the time.

Results land in `results/ab_<nodes>_<timestamp>/report.md` (gitignored).
