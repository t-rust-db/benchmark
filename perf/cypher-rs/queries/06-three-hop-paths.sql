SELECT a.src, a.dst, b.dst, c.dst, a.weight + b.weight + c.weight FROM edge a JOIN edge b ON b.src = a.dst JOIN edge c ON c.src = b.dst WHERE a.src = 5 ORDER BY 1, 2, 3, 4, 5
