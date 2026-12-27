MATCH (u:user)-[e]->(s:service)
RETURN u.name, s.name, type(e)
ORDER BY u.id, s.id, type(e)
