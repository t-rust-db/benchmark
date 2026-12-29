# cypher-rs performance: Cypher against the same query in SQL, on one graph file

.DEFAULT_GOAL := help

NODES ?= 100000
ROUNDS ?= 3
RUNS ?= 10
DB = data/graph_$(NODES).db
TOOL := . ../../lib/tool.sh && find_tool

.PHONY: help data ab clean

help: ## Show this help
	@echo ""
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z0-9_-]+:.*?## / { printf "  \033[36m%-7s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)
	@echo ""
	@echo "  Variables (make ab NODES=120):"
	@echo "    NODES      graph size (100000)"
	@echo "               120 = examples/graph-sim"
	@echo "    ONLY       one query: 04-hubs"
	@echo "    ROUNDS     rounds (3)"
	@echo "    RUNS       runs (10)"
	@echo "    CYPHER_RS  cypher-rs binary"
	@echo "    SQLITE_RS  sqlite-rs binary"
	@echo ""

data: ## Build the graph in data/
	@bin="$$($(TOOL) cypher-rs cypher-rs CYPHER_RS)" || exit 1; ./generate.sh "$$bin" $(DB) $(NODES)

$(DB):
	@$(MAKE) --no-print-directory data

ab: $(DB) ## Compare outputs, then time
	@cypher="$$($(TOOL) cypher-rs cypher-rs CYPHER_RS)" || exit 1; \
	sqlite="$$($(TOOL) sqlite-rs sqlite-rs SQLITE_RS)" || exit 1; \
	python3 ab.py --cypher-rs "$$cypher" --sqlite-rs "$$sqlite" --db $(DB) --nodes $(NODES) \
		--only "$(ONLY)" --rounds $(ROUNDS) --runs $(RUNS)

clean: ## Remove data/ and results/
	rm -rf data results
