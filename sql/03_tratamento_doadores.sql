SELECT data_nascimento
FROM doadores_tratada
WHERE data_nascimento NOT LIKE '____-__-__';

SELECT COUNT(*) AS vazias
FROM doadores_tratada
WHERE data_nascimento IS NULL;

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'doadores';

SELECT *
INTO doadores_tratada
FROM doadores

-- ============================================
-- Padroniza a data de nascimento para AAAA-MM-DD
-- ============================================
UPDATE doadores_tratada
SET data_nascimento = CASE

    -- Caso 1: datas no formato brasileiro (ex.: 29/06/1961)
    -- Lê o texto como data no padrão dia/mês/ano (103)
    -- e devolve como texto no padrão AAAA-MM-DD (23)
    WHEN data_nascimento LIKE '__/__/____'
        THEN CONVERT(nvarchar(10), CONVERT(date, data_nascimento, 103), 23)

    -- Caso 2: datas com barra e ano na frente (ex.: 2001/07/03)
    -- A ordem já está certa, só troca as barras por traços
    WHEN data_nascimento LIKE '____/__/__'
        THEN REPLACE(data_nascimento, '/', '-')

    -- Caso 3: datas já no padrão AAAA-MM-DD ou vazias (NULL)
    -- Mantém como estão
    ELSE data_nascimento

END;



SELECT data_nascimento
FROM doadores_tratada
WHERE data_nascimento NOT LIKE '____-__-__'

-- Converte a coluna de texto para o tipo data
ALTER TABLE doadores_tratada
ALTER COLUMN data_nascimento date;

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'doadores_tratada';


SELECT data_cadastro
FROM doadores_tratada
WHERE data_cadastro NOT LIKE '____-__-__';

SELECT COUNT(*) AS vazias
FROM doadores_tratada
WHERE data_cadastro IS NULL;

UPDATE doadores_tratada
SET data_cadastro = CASE

    -- Caso 1: datas no formato brasileiro (ex.: 29/06/1961)
    -- Lê o texto como data no padrão dia/mês/ano (103)
    -- e devolve como texto no padrão AAAA-MM-DD (23)
    WHEN data_cadastro LIKE '__/__/____'
        THEN CONVERT(nvarchar(10), CONVERT(date, data_cadastro, 103), 23)

    -- Caso 2: datas com barra e ano na frente (ex.: 2001/07/03)
    -- A ordem já está certa, só troca as barras por traços
    WHEN data_cadastro LIKE '____/__/__'
        THEN REPLACE(data_cadastro, '/', '-')

    -- Caso 3: datas já no padrão AAAA-MM-DD ou vazias (NULL)
    -- Mantém como estão
    ELSE data_cadastro

END;

ALTER TABLE doadores_tratada
ALTER COLUMN data_cadastro date;