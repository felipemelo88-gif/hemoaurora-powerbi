SELECT id_doacao, COUNT(*) AS qtd
FROM doacoes
GROUP BY id_doacao
HAVING COUNT(*) > 1
ORDER BY id_doacao;

SELECT
    CASE
        WHEN data_doacao IS NULL THEN 'Vazio'
        WHEN data_doacao LIKE '____-__-__' THEN 'AAAA-MM-DD'
        WHEN data_doacao LIKE '__/__/____' THEN 'DD/MM/AAAA'
        WHEN data_doacao LIKE '____/__/__' THEN 'AAAA/MM/DD'
        ELSE 'Outro formato'
    END AS formato,
    COUNT(*) AS qtd
FROM doacoes
GROUP BY
    CASE
        WHEN data_doacao IS NULL THEN 'Vazio'
        WHEN data_doacao LIKE '____-__-__' THEN 'AAAA-MM-DD'
        WHEN data_doacao LIKE '__/__/____' THEN 'DD/MM/AAAA'
        WHEN data_doacao LIKE '____/__/__' THEN 'AAAA/MM/DD'
        ELSE 'Outro formato'
    END;

    SELECT resultado_triagem, Count (*) qtd
    FROM doacoes
    group by resultado_triagem
    order by resultado_triagem

    SELECT volume_ml
    FROM doacoes
    WHERE volume_ml LIKE '%ML%'

    SELECT tipo_doacao, COUNT(*) AS qtd
FROM doacoes
GROUP BY tipo_doacao
ORDER BY tipo_doacao

SELECT volume_ml, COUNT(*) AS qtd
FROM doacoes
WHERE volume_ml LIKE '-%'
GROUP BY volume_ml;