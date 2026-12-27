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
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z0-9_-]+:.*?## / { printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)
	@echo ""
	@echo "  env: NODES (default 100000; 120 is examples/graph-sim), ONLY=<query>, ROUNDS (default 3),"
	@echo "       RUNS (default 10), CYPHER_RS=<binary> and SQLITE_RS=<binary> (else found by lib/tool.sh)"
	@echo ""

data: ## Build the graph of NODES nodes in data/
	@bin="$$($(TOOL) cypher-rs cypher-rs CYPHER_RS)" || exit 1; ./generate.sh "$$bin" $(DB) $(NODES)

$(DB):
	@$(MAKE) --no-print-directory data

ab: $(DB) ## Time each query as Cypher and as SQL, after checking the outputs are identical
	@cypher="$$($(TOOL) cypher-rs cypher-rs CYPHER_RS)" || exit 1; \
	sqlite="$$($(TOOL) sqlite-rs sqlite-rs SQLITE_RS)" || exit 1; \
	python3 ab.py --cypher-rs "$$cypher" --sqlite-rs "$$sqlite" --db $(DB) --nodes $(NODES) \
		--only "$(ONLY)" --rounds $(ROUNDS) --runs $(RUNS)

clean: ## Remove the generated graphs and run directories
	rm -rf data results
