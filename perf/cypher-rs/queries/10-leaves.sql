SELECT id, name FROM node n WHERE NOT EXISTS (SELECT 1 FROM edge e WHERE e.src = n.id) ORDER BY id
