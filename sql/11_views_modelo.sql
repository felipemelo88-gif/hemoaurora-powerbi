/* =====================================================================
   HemoAurora · Camada de modelo para o Power BI
   Rodar no SSMS, no banco do HemoAurora, depois do tratamento.

   ANTES DE RODAR: confira os nomes das suas tabelas tratadas e colunas.
   Este script supõe:
     dbo.unidades, dbo.hospitais                (vieram limpas)
     dbo.doadores_tratada, dbo.doacoes_tratadas,
     dbo.bolsas_tratada,  dbo.saidas_tratada    (cópias tratadas)
   com as mesmas colunas dos CSVs, datas já em DATE, componente em sigla
   (CH/PFC/CP/CRIO), status em 3 valores e saidas_tratada.bolsa_encontrada.
   Se algum nome for diferente, troque só o nome aqui.

   Por que views: o Power BI importa só o que a análise precisa, já no
   formato de esquema estrela, e o SQL continua sendo a fonte da verdade.
   "Hoje" do briefing = 31/10/2026.
   ===================================================================== */

/* ---------- DIMENSÕES ---------- */

CREATE OR ALTER VIEW dbo.vw_dUnidade AS
SELECT id_unidade,
       nome_unidade,
       cidade,
       meta_doacoes_mes
FROM dbo.unidades;
GO

CREATE OR ALTER VIEW dbo.vw_dHospital AS
SELECT id_hospital,
       nome_hospital,
       cidade
FROM dbo.hospitais;
GO

/* Doador sem o nome (o dashboard não usa e evita expor dado pessoal,
   mesmo fictício). Idade calculada em 31/10/2026 ("hoje" do briefing). */
CREATE OR ALTER VIEW dbo.vw_dDoador AS
WITH datas AS (
    -- as datas vêm em 3 formatos: aaaa-mm-dd, aaaa/mm/dd e dd/mm/aaaa
    SELECT d.*,
           CASE WHEN LTRIM(RTRIM(d.data_nascimento)) LIKE '[0-9][0-9][0-9][0-9][-/][0-9][0-9][-/][0-9][0-9]'
                     THEN TRY_CONVERT(date, REPLACE(LTRIM(RTRIM(d.data_nascimento)), '/', '-'), 23)
                WHEN LTRIM(RTRIM(d.data_nascimento)) LIKE '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                     THEN TRY_CONVERT(date, LTRIM(RTRIM(d.data_nascimento)), 103)
           END AS dt_nasc,
           CASE WHEN LTRIM(RTRIM(d.data_cadastro)) LIKE '[0-9][0-9][0-9][0-9][-/][0-9][0-9][-/][0-9][0-9]'
                     THEN TRY_CONVERT(date, REPLACE(LTRIM(RTRIM(d.data_cadastro)), '/', '-'), 23)
                WHEN LTRIM(RTRIM(d.data_cadastro)) LIKE '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
                     THEN TRY_CONVERT(date, LTRIM(RTRIM(d.data_cadastro)), 103)
           END AS dt_cad
    FROM dbo.doadores_tratada AS d
),
base AS (
    SELECT id_doador, sexo, tipo_sanguineo, cidade,
           dt_nasc AS data_nascimento,
           dt_cad  AS data_cadastro,
           CASE WHEN dt_nasc IS NULL THEN NULL
                ELSE (20261031 - CONVERT(int, CONVERT(char(8), dt_nasc, 112))) / 10000
           END AS idade_hoje
    FROM datas
)
SELECT id_doador,
       CASE sexo WHEN 'F' THEN 'Feminino' WHEN 'M' THEN 'Masculino' END AS sexo,
       data_nascimento,
       idade_hoje,
       CASE WHEN idade_hoje IS NULL THEN 'Não informado'
            WHEN idade_hoje < 30 THEN '18 a 29'
            WHEN idade_hoje < 40 THEN '30 a 39'
            WHEN idade_hoje < 50 THEN '40 a 49'
            WHEN idade_hoje < 60 THEN '50 a 59'
            ELSE '60 ou mais'
       END AS faixa_etaria,
       CASE WHEN idade_hoje IS NULL THEN 9
            WHEN idade_hoje < 30 THEN 1
            WHEN idade_hoje < 40 THEN 2
            WHEN idade_hoje < 50 THEN 3
            WHEN idade_hoje < 60 THEN 4
            ELSE 5
       END AS faixa_etaria_ordem,
       tipo_sanguineo,
       cidade,
       data_cadastro
FROM base;
GO

CREATE OR ALTER VIEW dbo.vw_dComponente AS
SELECT * FROM (VALUES
    ('CH',   'Concentrado de Hemácias',  1),
    ('PFC',  'Plasma Fresco Congelado',  2),
    ('CP',   'Concentrado de Plaquetas', 3),
    ('CRIO', 'Crioprecipitado',          4)
) AS c (componente, nome_componente, ordem);
GO

CREATE OR ALTER VIEW dbo.vw_dTipoSanguineo AS
SELECT * FROM (VALUES
    ('O-',  'O',  'Negativo', 1),
    ('O+',  'O',  'Positivo', 2),
    ('A-',  'A',  'Negativo', 3),
    ('A+',  'A',  'Positivo', 4),
    ('B-',  'B',  'Negativo', 5),
    ('B+',  'B',  'Positivo', 6),
    ('AB-', 'AB', 'Negativo', 7),
    ('AB+', 'AB', 'Positivo', 8)
) AS t (tipo_sanguineo, grupo_abo, fator_rh, ordem);
GO

/* ---------- FATOS ---------- */

CREATE OR ALTER VIEW dbo.vw_fDoacoes AS
SELECT id_doacao,
       id_doador,
       id_unidade,
       data_doacao,
       tipo_doacao,
       resultado_triagem,
       motivo_inaptidao,
       volume_ml
FROM dbo.doacoes_tratadas;
GO

/* Bolsa ganha a unidade da doação de origem (para o filtro de unidade).
   Ficam fora as 19 bolsas produzidas em 01/11/2026: depois do "hoje"
   do briefing, ou seja, ainda não existiam em 31/10/2026. */
CREATE OR ALTER VIEW dbo.vw_fBolsas AS
SELECT b.id_bolsa,
       b.id_doacao,
       d.id_unidade,
       b.componente,
       b.tipo_sanguineo,
       b.data_producao,
       b.data_validade,
       b.status,
       b.motivo_descarte,
       b.data_baixa
FROM dbo.bolsas_tratada AS b
JOIN dbo.doacoes_tratadas AS d ON d.id_doacao = b.id_doacao
WHERE b.data_producao <= '2026-10-31';
GO

/* Saída já carrega componente, tipo, unidade e data de produção da bolsa.
   Assim a fato de saídas fica ligada direto às dimensões (estrela, sem
   depender da fato de bolsas). As 12 saídas órfãs ficam fora. */
CREATE OR ALTER VIEW dbo.vw_fSaidas AS
SELECT s.id_saida,
       s.id_bolsa,
       s.id_hospital,
       d.id_unidade,
       b.componente,
       b.tipo_sanguineo,
       b.data_producao,
       s.data_saida,
       DATEDIFF(day, b.data_producao, s.data_saida) AS dias_producao_saida
FROM dbo.saidas_tratada AS s
JOIN dbo.bolsas_tratada  AS b ON b.id_bolsa  = s.id_bolsa
JOIN dbo.doacoes_tratadas AS d ON d.id_doacao = b.id_doacao
WHERE s.bolsa_encontrada = 'Sim';
GO

/* ---------- CONFERÊNCIA (o resultado esperado está no comentário) ---------- */
SELECT 'vw_fDoacoes' AS view_, COUNT(*) AS linhas FROM dbo.vw_fDoacoes   -- 5.111
UNION ALL SELECT 'vw_fBolsas', COUNT(*) FROM dbo.vw_fBolsas             -- 11.305
UNION ALL SELECT 'vw_fSaidas', COUNT(*) FROM dbo.vw_fSaidas             -- 8.340
UNION ALL SELECT 'vw_dDoador', COUNT(*) FROM dbo.vw_dDoador             -- 2.500
UNION ALL SELECT 'vw_dUnidade', COUNT(*) FROM dbo.vw_dUnidade           -- 3
UNION ALL SELECT 'vw_dHospital', COUNT(*) FROM dbo.vw_dHospital;        -- 6
