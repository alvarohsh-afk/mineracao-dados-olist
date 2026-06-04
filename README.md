# 📊 Mineração de Dados e Análise Geográfica (E-commerce Olist)

Este projeto realiza uma análise profunda do ecossistema de vendas da Olist, focando em comportamento geográfico e métricas financeiras.

## 🚀 Melhorias Técnicas Implementadas
O projeto foi refatorado para seguir boas práticas de **Engenharia de Dados**, incluindo:
- **Reprodutibilidade:** Uso de semente fixa (`set.seed`) para amostragem fiel.
- **Integridade de Dados:** Travas de segurança (`stopifnot`) para evitar duplicidade em Joins.
- **Eficiência:** Amostragem estatística sem reposição (`replace = FALSE`) garantindo a densidade demográfica real no mapa.
- **Análise Estatística:** Cálculo do Índice HHI (Concentração de Mercado) e análise de outliers no ticket médio.

## 📈 Insights de Negócio
- Identificação de clusters de consumo por densidade demográfica.
- Ranking de faturamento consolidado por Estado.
- Auditoria de qualidade com apenas 0.28% de perda na base de geolocalização.

## 🛠️ Tecnologias
- R Language
- Tidyverse (dplyr, ggplot2, readr)
