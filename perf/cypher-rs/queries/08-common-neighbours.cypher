MATCH (a)-->(t)<--(b)
WHERE a.id < b.id
RETURN a.id, b.id, t.id
ORDER BY a.id, b.id, t.id
