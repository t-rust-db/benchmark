MATCH (n)-[e]-()
RETURN n.id, count(e) AS degree
ORDER BY degree DESC, n.id
LIMIT 10
