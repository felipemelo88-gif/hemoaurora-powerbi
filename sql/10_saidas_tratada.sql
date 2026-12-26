SELECT*
INTO saidas_tratada
from saidas

ALTER TABLE saidas_tratada
ADD bolsa_encontrada nvarchar(3)

UPDATE saidas_tratada
SET bolsa_encontrada = CASE
    WHEN id_bolsa IN (SELECT id_bolsa FROM bolsas_tratada) THEN 'Sim'
    ELSE N'Não'
END;

SELECT bolsa_encontrada, COUNT(*) AS qtd
FROM saidas_tratada
GROUP BY bolsa_encontrada;

SELECT
    CASE
        WHEN data_saida IS NULL THEN 'Vazio'
        WHEN data_saida LIKE '____-__-__' THEN 'AAAA-MM-DD'
        WHEN data_saida LIKE '__/__/____' THEN 'DD/MM/AAAA'
        WHEN data_saida LIKE '____/__/__' THEN 'AAAA/MM/DD'
        ELSE 'Outro formato'
    END AS formato,
    COUNT(*) AS qtd
FROM saidas_tratada
GROUP BY
    CASE
        WHEN data_saida IS NULL THEN 'Vazio'
        WHEN data_saida LIKE '____-__-__' THEN 'AAAA-MM-DD'
        WHEN data_saida LIKE '__/__/____' THEN 'DD/MM/AAAA'
        WHEN data_saida LIKE '____/__/__' THEN 'AAAA/MM/DD'
        ELSE 'Outro formato'
    END;

    UPDATE saidas_tratada
SET data_saida = CASE
    WHEN data_saida LIKE '__/__/____'
        THEN CONVERT(nvarchar(10), CONVERT(date, data_saida, 103), 23)
    WHEN data_saida LIKE '____/__/__'
        THEN REPLACE(data_saida, '/', '-')
    ELSE data_saida
END;


ALTER TABLE saidas_tratada ALTER COLUMN data_saida date;

Select data_saida
from saidas_tratada
where data_saida NOT LIKE '____-__-__'