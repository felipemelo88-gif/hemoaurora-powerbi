SELECT *
INTO bolsas_tratada
from bolsas

Select*
from bolsas_tratada

UPDATE bolsas_tratada
SET status = CASE
    WHEN status IN ('DESCARTADA') THEN 'Descartada'
    WHEN status IN ('Disponível') THEN N'Disponível'
    WHEN status IN ('Transfundida') THEN 'Transfundida'
    ELSE status
END;

SELECT [status] COLLATE Latin1_General_CS_AS AS status, COUNT(*) AS qtd
FROM bolsas_tratada
GROUP BY [status] COLLATE Latin1_General_CS_AS
ORDER BY status;

UPDATE bolsas_tratada
SET componente = CASE
    WHEN status IN ('DESCARTADA') THEN 'Descartada'
    WHEN status IN ('Disponível') THEN N'Disponível'
    WHEN status IN ('Transfundida') THEN 'Transfundida'
    ELSE status
END;

SELECT componente COLLATE Latin1_General_CS_AS AS componente, COUNT(*) AS qtd
FROM bolsas_tratada
GROUP BY componente COLLATE Latin1_General_CS_AS
ORDER BY componente;

UPDATE bolsas_tratada
SET componente = CASE
    WHEN componente IN ('Concentrado de Hemácias','CH') THEN 'CH'
    WHEN componente IN ('Concentrado de Plaquetas', 'CP') THEN 'CP'
    WHEN componente IN ('Crioprecipitado', 'CRIO') THEN 'CRIO'
    WHEN componente IN ('Plasma Fresco Congelado', 'PFC') THEN 'PFC'
    ELSE componente
END;

ALTER TABLE bolsas_tratada ALTER COLUMN data_producao date;
ALTER TABLE bolsas_tratada ALTER COLUMN data_validade date;
ALTER TABLE bolsas_tratada ALTER COLUMN data_baixa date;

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'bolsas_tratada'

-- Conta as bolsas com datas fora da ordem lógica
SELECT COUNT(*) AS bolsas_com_datas_incoerentes
FROM bolsas_tratada
WHERE data_validade < data_producao    -- venceu antes de ser produzida?
   OR data_baixa < data_producao;      -- saiu do estoque antes de ser produzida?