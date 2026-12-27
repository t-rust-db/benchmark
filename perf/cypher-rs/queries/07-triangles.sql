SELECT a.src, a.dst, b.dst FROM edge a JOIN edge b ON b.src = a.dst JOIN edge c ON c.src = b.dst AND c.dst = a.src WHERE a.src < a.dst AND a.src < b.dst ORDER BY 1, 2, 3
