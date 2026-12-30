SELECT a.id, b.id, t.id FROM node a JOIN edge e1 ON e1.src = a.id JOIN node t ON t.id = e1.dst JOIN edge e2 ON e2.dst = t.id JOIN node b ON b.id = e2.src WHERE a.id < b.id ORDER BY 1, 2, 3
