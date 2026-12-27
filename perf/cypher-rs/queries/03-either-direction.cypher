MATCH ({id: 33})--(n)
RETURN DISTINCT n.id
ORDER BY n.id
