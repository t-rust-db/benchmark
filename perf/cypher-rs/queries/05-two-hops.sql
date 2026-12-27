SELECT DISTINCT b.dst FROM edge a JOIN edge b ON b.src = a.dst WHERE a.src = 10 AND b.dst NOT IN (SELECT dst FROM edge WHERE src = 10) ORDER BY 1
