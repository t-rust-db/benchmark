SELECT a.src, b.src, a.dst FROM edge a JOIN edge b ON b.dst = a.dst AND a.src < b.src ORDER BY 1, 2, 3
