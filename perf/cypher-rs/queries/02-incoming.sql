SELECT e.kind, n.name FROM edge e JOIN node n ON n.id = e.src WHERE e.dst = 30 ORDER BY 1, 2
