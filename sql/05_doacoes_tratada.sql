SELECT *
FROM doacoes_tratadas

WITH repetidos AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY id_doacao ORDER BY id_doacao) AS num
    FROM doacoes_tratadas
)
DELETE FROM repetidos
WHERE num > 1;

SELECT COUNT(*) AS total FROM doacoes_tratadas;

SELECT COUNT(*) AS total_linhas,
       COUNT(DISTINCT id_doacao) AS ids_diferentes
FROM doacoes_tratadas;

UPDATE doacoes_tratadas
SET tipo_doacao = CASE
    WHEN tipo_doacao IN ('Espontânea', 'espontanea', 'ESPONTÂNEA') THEN N'Espontânea'
    WHEN tipo_doacao IN ('Reposição', 'reposicao', 'Repos.') THEN N'Reposição'
    ELSE tipo_doacao
END;

SELECT tipo_doacao
FROM doacoes_tratadas
GROUP BY tipo_doacao



UPDATE doacoes_tratadas
SET volume_ml = TRIM(REPLACE(REPLACE(volume_ml, 'ml', ''), '.0', ''));

SELECT volume_ml
FROM doacoes_tratadas
WHERE volume_ml LIKE '%ml%' OR volume_ml LIKE '%.%';

UPDATE doacoes_tratadas
SET volume_ml = CASE
    WHEN volume_ml IN ('0') THEN NULL
    WHEN volume_ml IN ('-450') THEN '450'
    ELSE volume_ml
END;

SELECT volume_ml, COUNT(*) AS qtd
FROM doacoes_tratadas
WHERE volume_ml IN ('0', '-450') OR volume_ml IS NULL
GROUP BY volume_ml;

SELECT resultado_triagem,
       COUNT(*) AS total,
       COUNT(volume_ml) AS com_volume
FROM doacoes_tratadas
GROUP BY resultado_triagem;

ALTER TABLE doacoes_tratadas
ALTER COLUMN volume_ml int;

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'doacoes_tratadas';

UPDATE doadores_tratada
SET data_cadastro = CASE

    -- Caso 1: datas no formato brasileiro (ex.: 29/06/1961)
    -- Lê o texto como data no padrão dia/mês/ano (103)
    -- e devolve como texto no padrão AAAA-MM-DD (23)
    WHEN data_cadastro LIKE '__/__/____'
        THEN CONVERT(nvarchar(10), CONVERT(date, data_cadastro, 103), 23)

    WHEN data_cadastro LIKE '____/__/__'
        THEN REPLACE(data_cadastro, '/', '-')
    ELSE data_cadastro

END;

-- ============================================
-- Padroniza a data da doação para AAAA-MM-DD
-- ============================================
UPDATE doacoes_tratadas
SET data_doacao = CASE

    -- Caso 1: formato brasileiro (ex.: 29/06/2025)
    -- Lê como dia/mês/ano (103) e devolve como AAAA-MM-DD (23)
    WHEN data_doacao LIKE '__/__/____'
        THEN CONVERT(nvarchar(10), CONVERT(date, data_doacao, 103), 23)

    -- Caso 2: barra com ano na frente (ex.: 2026/01/03)
    -- Só troca as barras por traços
    WHEN data_doacao LIKE '____/__/__'
        THEN REPLACE(data_doacao, '/', '-')

    -- Caso 3: já no padrão, mantém
    ELSE data_doacao

END;

-- Conferência: deve voltar vazio
SELECT data_doacao
FROM doacoes_tratadas
WHERE data_doacao NOT LIKE '____-__-__';

-- Converte a coluna para o tipo data
ALTER TABLE doacoes_tratadas
ALTER COLUMN data_doacao date;

-- 1. Tipos das colunas
-- Esperado: data_doacao = date | volume_ml = int
SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'doacoes_tratadas';

SELECT COUNT(*) AS total_linhas,
       COUNT(DISTINCT id_doacao) AS ids_diferentes
FROM doacoes_tratadas;

SELECT MIN(volume_ml) AS menor_volume,
       MAX(volume_ml) AS maior_volume,
       AVG(volume_ml) AS media_volume,
       COUNT(*) - COUNT(volume_ml) AS nulos
FROM doacoes_tratadas;


SELECT MIN(data_doacao) AS primeira_doacao,
       MAX(data_doacao) AS ultima_doacao,
       COUNT(*) - COUNT(data_doacao) AS datas_vazias
FROM doacoes_tratadas;