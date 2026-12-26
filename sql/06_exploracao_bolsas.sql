SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'bolsas'

SELECT *
FROM bolsas


SELECT v.coluna,
    CASE
        WHEN v.valor IS NULL THEN 'Vazio'
        WHEN v.valor LIKE '____-__-__' THEN 'AAAA-MM-DD'
        WHEN v.valor LIKE '__/__/____' THEN 'DD/MM/AAAA'
        WHEN v.valor LIKE '____/__/__' THEN 'AAAA/MM/DD'
        ELSE 'Outro formato'
    END AS formato,
    COUNT(*) AS qtd
FROM bolsas
CROSS APPLY (VALUES
    ('data_producao', data_producao),
    ('data_validade', data_validade),
    ('data_baixa',    data_baixa)
) AS v(coluna, valor)
GROUP BY v.coluna,
    CASE
        WHEN v.valor IS NULL THEN 'Vazio'
        WHEN v.valor LIKE '____-__-__' THEN 'AAAA-MM-DD'
        WHEN v.valor LIKE '__/__/____' THEN 'DD/MM/AAAA'
        WHEN v.valor LIKE '____/__/__' THEN 'AAAA/MM/DD'
        ELSE 'Outro formato'
    END
ORDER BY v.coluna;

SELECT componente, status, count (*) as qtd
FROM bolsas 
WHERE data_baixa IS NULL
GROUP BY status, componente

SELECT componente, Count (*) qtd
FROM bolsas
GROUP BY componente
ORDER BY componente

SELECT status, Count (*) qtd
FROM bolsas
GROUP BY status
ORDER BY status

SELECT [status] COLLATE Latin1_General_CS_AS AS status, COUNT(*) AS qtd
FROM bolsas
GROUP BY [status] COLLATE Latin1_General_CS_AS
ORDER BY status;

SELECT tipo_sanguineo COLLATE Latin1_General_CS_AS AS tipo_sanguineo, COUNT(*) AS qtd
FROM bolsas
GROUP BY tipo_sanguineo COLLATE Latin1_General_CS_AS
ORDER BY tipo_sanguineo;

SELECT motivo_descarte COLLATE Latin1_General_CS_AS AS motivo_descarte, COUNT(*) AS qtd
FROM bolsas
GROUP BY motivo_descarte COLLATE Latin1_General_CS_AS
ORDER BY motivo_descarte;

SELECT id_bolsa, Count (*) qtd
FROM bolsas
GROUP BY id_bolsa
HAVING COUNT (*) > 1
ORDER BY id_bolsa

UPDATE bolsas
SET status = CASE
    WHEN status IN ('DESCARTADA') THEN 'Descartada'
    WHEN status IN ('Disponível') THEN N'Disponível'
    WHEN status IN ('Transfundida') THEN 'Transfundida'
    ELSE bolsas
END;