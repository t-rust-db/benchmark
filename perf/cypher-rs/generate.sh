#!/usr/bin/env bash
# Builds a benchmark graph: examples/graph-sim scaled from 120 nodes to N.
#
#   ./generate.sh <cypher-rs binary> <database> <nodes>
#
# Half the nodes form a chain with shortcuts and back edges, a third a
# 3-ary tree and the rest a ring with chords. The tables are the ones
# `cypher-rs .schema init` creates; sqlite3 fills them. With 120 nodes the
# rows are exactly graph-sim's seed.
set -euo pipefail

[ $# -eq 3 ] || { echo "usage: $0 <cypher-rs> <database> <nodes>" >&2; exit 2; }
CYPHER="$1" DB="$2" N="$3"
CHAIN=$((N / 2))
TREE_END=$((CHAIN + N / 3))
ROOT_ID=$((CHAIN + 1))
RING_START=$((TREE_END + 1))
RING=$((N - TREE_END))

mkdir -p "$(dirname "$DB")"
rm -f "$DB" "$DB.tmp"
"$CYPHER" "$DB.tmp" '.schema init' >/dev/null
sqlite3 -bail "$DB.tmp" <<SQL
PRAGMA foreign_keys = ON;
BEGIN;
CREATE TEMP TABLE seq(n INTEGER PRIMARY KEY);
WITH RECURSIVE c(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM c WHERE n < $N)
INSERT INTO seq SELECT n FROM c;
INSERT INTO node SELECT n,
    CASE n % 3 WHEN 0 THEN 'host' WHEN 1 THEN 'service' ELSE 'user' END,
    'n' || n FROM seq;
INSERT INTO edge SELECT n, n + 1, 'next', 1 + n % 4 FROM seq WHERE n < $CHAIN;
INSERT INTO edge SELECT n, n + 7, 'skip', 9 FROM seq WHERE n <= $CHAIN - 7 AND n % 5 = 0;
INSERT INTO edge SELECT n, n - 3, 'back', 2 FROM seq WHERE n <= $CHAIN AND n > 3 AND n % 11 = 0;
INSERT INTO edge SELECT n + 2, n, 'loop', 3 FROM seq WHERE n <= $CHAIN - 2 AND n % 20 = 4;
INSERT INTO edge SELECT $ROOT_ID + (n - $ROOT_ID - 1) / 3, n, 'child', 1 + n % 5
    FROM seq WHERE n BETWEEN $ROOT_ID + 1 AND $TREE_END;
INSERT INTO edge SELECT n, $RING_START + (n - $RING_START + 1) % $RING, 'ring', 1
    FROM seq WHERE n >= $RING_START;
INSERT INTO edge SELECT n, $RING_START + (n - $RING_START + 8) % $RING, 'chord', 5
    FROM seq WHERE n >= $RING_START AND n % 4 = 0;
COMMIT;
SQL
mv "$DB.tmp" "$DB"
echo "$DB: $(sqlite3 "$DB" 'SELECT COUNT(*) FROM node') nodes, $(sqlite3 "$DB" 'SELECT COUNT(*) FROM edge') edges" >&2
