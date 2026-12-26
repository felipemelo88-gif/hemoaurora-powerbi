# HemoAurora: painel de um centro de hemoterapia

Sou biomédico, trabalhei mais de 6 anos com hemoterapia e hoje atuo com análise de dados. Neste projeto juntei as duas coisas: um painel que acompanha a bolsa de sangue desde a doação até a chegada ao hospital.

O HemoAurora não existe e **todos os dados são fictícios**. São 3 unidades de coleta e 6 hospitais atendidos, de 01/01/2025 a 31/10/2026.

![Capa do painel](imagens/01_capa.png)

## O que o painel responde

**Captação:** estamos batendo a meta? Por que perdemos doadores na triagem? Quem doa?

![Página de Captação](imagens/02_captacao.png)

**Estoque e descarte:** quanto produzimos, quanto descartamos e o que temos hoje?

![Página de Estoque e descarte](imagens/03_estoque.png)

**Distribuição:** para quem enviamos e em quanto tempo a bolsa sai?

![Página de Distribuição](imagens/04_distribuicao.png)

## O que os números mostram

- Foram 5.111 doações, 64,5% da meta. Nenhuma das 3 unidades chegou lá.
- 17,4% das bolsas foram descartadas, e 84,1% desses descartes foram por vencimento.
- Plaqueta é o que mais se perde: 29,7% de descarte. Ela vence em 5 dias.
- O A- é o tipo com menos hemácias em estoque: 10 dias de cobertura.

## Como foi feito

1. **SQL Server:** tratei as tabelas de doadores, doações, bolsas e saídas. Tirei duplicados, corrigi datas, padronizei categorias e separei 12 saídas que não tinham bolsa correspondente. Os scripts estão em [`sql/`](sql).
2. **Modelo:** esquema estrela com tabela calendário, a partir das views em [`11_views_modelo.sql`](sql/11_views_modelo.sql).
3. **Power BI:** medidas em DAX, capa clicável, três páginas e um layout para celular. O relatório está em PBIP, então dá para ler o código aqui mesmo no GitHub.
4. **Conferência:** os indicadores foram recalculados em Python, fora do Power BI, e comparados com o painel.

Usei o Claude (IA) como auxiliar e para revisão. Eu conferi o painel aberto no Power BI, e os cortes que apareceram na tela foram corrigidos.

O passo a passo, com o antes e depois e o motivo de cada decisão, está na [documentação completa](docs/HemoAurora_Documentacao_Final.docx).

![Versão para celular](imagens/05_celular.png)

## Como abrir

Abra `Hemo Aurora.pbip` no Power BI Desktop. A conexão aponta para um SQL Server local (`localhost`, banco `HemoAurora`) e os dados brutos não estão aqui, então sem esse banco o relatório abre vazio.

## Contato

[LinkedIn](https://www.linkedin.com/in/felipe-de-moraes-melo)
