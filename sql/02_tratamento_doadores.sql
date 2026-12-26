UPDATE doadores_tratada
SET sexo = CASE
    WHEN sexo IN ('F', 'Feminino') THEN 'F'
    WHEN sexo IN ('M', 'Masculino') THEN 'M'
    ELSE sexo
END;


select sexo
from doadores_tratada
group by sexo
order by sexo


UPDATE doadores_tratada
SET tipo_sanguineo = REPLACE(REPLACE(UPPER(TRIM(tipo_sanguineo)), ' POS', '+'), ' NEG', '-');


select distinct tipo_sanguineo
from doadores_tratada
group by tipo_sanguineo
order by tipo_sanguineo



UPDATE doadores_tratada
SET cidade = CASE
    WHEN TRIM(cidade) IN ('São Paulo', 'Sao Paulo', 'sp') THEN N'São Paulo'
    WHEN TRIM(cidade) = 'Guarulhos'    THEN 'Guarulhos'
    WHEN TRIM(cidade) = 'Osasco'       THEN 'Osasco'
    WHEN TRIM(cidade) = N'Santo André' THEN N'Santo André'
    ELSE cidade
END;



Select cidade 
FROM doadores_tratada
GROUP BY cidade
order by cidade



WITH repetidos AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY id_doador ORDER BY id_doador) AS num
    FROM doadores_tratada
)
DELETE FROM repetidos
WHERE num > 1;


SELECT COUNT(*) AS total_linhas,
       COUNT(DISTINCT id_doador) AS ids_diferentes
FROM doadores_tratada;