MATCH (a {id: 10})-->()-->(n)
WHERE NOT (a)-->(n)
RETURN DISTINCT n.id
ORDER BY n.id
