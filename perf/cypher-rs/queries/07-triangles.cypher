MATCH (a)-->(b)-->(c)-->(a)
WHERE a.id < b.id AND a.id < c.id
RETURN a.id, b.id, c.id
ORDER BY a.id, b.id, c.id
