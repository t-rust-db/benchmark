SELECT u.name, s.name, e.kind FROM node u JOIN edge e ON e.src = u.id JOIN node s ON s.id = e.dst WHERE u.label = 'user' AND s.label = 'service' ORDER BY u.id, s.id, e.kind
