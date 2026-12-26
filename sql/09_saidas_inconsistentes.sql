SELECT s.*
INTO saidas_inconsistentes
FROM saidas s
LEFT JOIN bolsas_tratada b
    ON s.id_bolsa = b.id_bolsa
WHERE b.id_bolsa IS NULL;