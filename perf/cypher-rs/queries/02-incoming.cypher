MATCH (n)-[e]->(a {id: 30})
RETURN type(e), n.name
ORDER BY type(e), n.name
