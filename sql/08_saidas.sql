SELECT *
FROM saidas

-- Verificar se há duplicidade
SELECT id_saida, COUNT (*) AS QTD
FROM saidas
GROUP BY id_saida
HAVING COUNT (*) > 1
ORDER BY id_saida

-- Verificar a quantidade de vezes que os elementos apareceram
SELECT id_hospital, COUNT (*) AS QTD
FROM saidas
GROUP BY id_hospital
ORDER BY id_hospital

SELECT data_saida, COUNT (*) AS QTD
FROM saidas
GROUP BY data_saida
ORDER BY data_saida

-- Verificar os formatos das datas
SELECT
    CASE
        WHEN data_saida IS NULL THEN 'Vazio'
        WHEN data_saida LIKE '____-__-__' THEN 'AAAA-MM-DD'
        WHEN data_saida LIKE '__/__/____' THEN 'DD/MM/AAAA'
        WHEN data_saida LIKE '____/__/__' THEN 'AAAA/MM/DD'
        ELSE 'Outro formato'
    END AS formato,
    COUNT(*) AS qtd
FROM saidas
GROUP BY
    CASE
        WHEN data_saida IS NULL THEN 'Vazio'
        WHEN data_saida LIKE '____-__-__' THEN 'AAAA-MM-DD'
        WHEN data_saida LIKE '__/__/____' THEN 'DD/MM/AAAA'
        WHEN data_saida LIKE '____/__/__' THEN 'AAAA/MM/DD'
        ELSE 'Outro formato'
    END;

--Verficar os números lançados que estão no fim
SELECT *
FROM saidas
ORDER BY id_saida DESC

-- Saídas cujo id_bolsa não existe na tabela de bolsas
SELECT s.*
FROM saidas s
LEFT JOIN bolsas_tratada b
    ON s.id_bolsa = b.id_bolsa
WHERE b.id_bolsa IS NULL;