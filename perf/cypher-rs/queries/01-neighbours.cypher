MATCH (a {id: 30})-[e]->(n)
RETURN type(e), n.name
ORDER BY type(e), n.name
