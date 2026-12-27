MATCH (a {id: 5})-[x]->(b)-[y]->(c)-[z]->(d)
RETURN a.id, b.id, c.id, d.id, x.weight + y.weight + z.weight AS total
ORDER BY a.id, b.id, c.id, d.id, total
