# ==============================================================================
# PROJETO: Mineração de Dados e Análise Geográfica (Dataset Olist)
# AUTOR: Alvaro Hudson
# TECNOLOGIAS: R Language, Tidyverse (dplyr, readr, ggplot2)
# ==============================================================================

library(tidyverse)

# Garante a reprodutibilidade da amostragem do mapa
set.seed(42)

# DEFINIÇÃO DOS CAMINHOS REAIS DOS SEUS ARQUIVOS
caminho_dados  <- "C:/Users/alvar/Downloads/archive/"
caminho_projeto <- "C:/Users/alvar/Documents/Meus_Estudos_Oracle/mineracao-dados-olist/"

# VALIDAÇÃO DE SEGURANÇA: Verifica se as planilhas estão mesmo no Downloads
arquivos_obrigatorios <- c("olist_orders_dataset.csv", "olist_order_items_dataset.csv", 
                          "olist_customers_dataset.csv", "olist_geolocation_dataset.csv")

for (arquivo in arquivos_obrigatorios) {
  if (!file.exists(paste0(caminho_dados, arquivo))) {
    stop(paste("ERRO CRÍTICO: O arquivo", arquivo, "não foi encontrado em", caminho_dados))
  }
}

# 2. IMPORTAÇÃO DOS DADOS BRUTOS -----------------------------------------------
cat("Carregando bases de dados de forma segura...\n")
pedidos  <- read_csv(paste0(caminho_dados, "olist_orders_dataset.csv"), show_col_types = FALSE)
itens    <- read_csv(paste0(caminho_dados, "olist_order_items_dataset.csv"), show_col_types = FALSE)
clientes <- read_csv(paste0(caminho_dados, "olist_customers_dataset.csv"), show_col_types = FALSE)
geo      <- read_csv(paste0(caminho_dados, "olist_geolocation_dataset.csv"), show_col_types = FALSE)

# Auditoria de Integridade (Prevenindo registros duplicados fantasmas)
stopifnot(nrow(clientes) == nrow(distinct(clientes, customer_id)))

# 3. TRATAMENTO E GEOLOCALIZAÇÃO SIMPLIFICADA ---------------------------------
cat("Tratando e agregando coordenadas por CEP...\n")
geo_simplificada <- geo %>%
  group_by(geolocation_zip_code_prefix) %>%
  summarise(
    lat = mean(geolocation_lat, na.rm = TRUE),
    lng = mean(geolocation_lng, na.rm = TRUE),
    cidade = first(geolocation_city),
    estado = first(geolocation_state)
  ) %>%
  ungroup()

comportamento_geo <- clientes %>%
  left_join(geo_simplificada, by = c("customer_zip_code_prefix" = "geolocation_zip_code_prefix")) %>%
  left_join(pedidos, by = "customer_id")

# 4. ANÁLISE FINANCEIRA E TICKET MÉDIO POR ESTADO -----------------------------
cat("Calculando métricas financeiras...\n")
faturamento_pedidos <- itens %>%
  group_by(order_id) %>%
  summarise(valor_total_pedido = sum(price, na.rm = TRUE))

geo_financeiro <- comportamento_geo %>%
  left_join(faturamento_pedidos, by = "order_id")

ranking_estados <- geo_financeiro %>%
  filter(!is.na(customer_state), !is.na(valor_total_pedido)) %>%
  group_by(customer_state) %>%
  summarise(
    qtd_pedidos = n(),
    faturamento_total = sum(valor_total_pedido),
    ticket_medio = mean(valor_total_pedido)
  ) %>%
  arrange(desc(faturamento_total))

cat("\n--- Ranking de Faturamento por Estado ---\n")
print(ranking_estados)

# RELATÓRIO DE AUDITORIA DE QUALIDADE
total_clientes <- nrow(clientes)
clientes_sem_geo <- sum(is.na(comportamento_geo$lat))
pct_perda <- (clientes_sem_geo / total_clientes) * 100

cat("\n--- RELATÓRIO DE AUDITORIA DE QUALIDADE DOS DADOS ---\n")
cat(sprintf("-> Total de Clientes Analisados: %d\n", total_clientes))
cat(sprintf("-> Clientes sem correspondência de CEP/Geolocalização: %d (%.2f%%
