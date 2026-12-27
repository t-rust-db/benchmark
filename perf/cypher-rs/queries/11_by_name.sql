SELECT e.kind, n.name FROM node a JOIN edge e ON e.src = a.id JOIN node n ON n.id = e.dst WHERE a.name = 'n30' ORDER BY 1, 2
