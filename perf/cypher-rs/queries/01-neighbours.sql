SELECT e.kind, n.name FROM edge e JOIN node n ON n.id = e.dst WHERE e.src = 30 ORDER BY 1, 2
