# ==============================================================================
# PROJETO: Mineração de Dados e Análise Geográfica (Dataset Olist)
# AUTOR: Alvaro Hudson
# TECNOLOGIAS: R Language, Tidyverse (dplyr, readr, ggplot2)
# ==============================================================================

# 1. CARREGAMENTO DAS BIBLIOTECAS E DIRETÓRIO ----------------------------------
library(tidyverse)

# Definindo o caminho da pasta onde estão os arquivos baixados
caminho <- "C:/Users/alvar/Downloads/archive/"

# 2. IMPORTAÇÃO DOS DADOS BRUTOS -----------------------------------------------
cat("Carregando bases de dados...\n")
pedidos    <- read_csv(paste0(caminho, "olist_orders_dataset.csv"))
itens      <- read_csv(paste0(caminho, "olist_order_items_dataset.csv"))
clientes   <- read_csv(paste0(caminho, "olist_customers_dataset.csv"))
geo        <- read_csv(paste0(caminho, "olist_geolocation_dataset.csv"))

# 3. TRATAMENTO E GEOLOCALIZAÇÃO SIMPLIFICADA ---------------------------------
cat("Tratando e agregando coordenadas por CEP...\n")

# Agrupando a geo por CEP para tirar a média de lat/long e otimizar a memória
geo_simplificada <- geo %>%
  group_by(geolocation_zip_code_prefix) %>%
  summarise(
    lat = mean(geolocation_lat),
    lng = mean(geolocation_lng),
    cidade = first(geolocation_city),
    estado = first(geolocation_state)
  )

# Criando a grande base unificada de comportamento geográfico
comportamento_geo <- clientes %>%
  left_join(geo_simplificada, by = c("customer_zip_code_prefix" = "geolocation_zip_code_prefix")) %>%
  left_join(pedidos, by = "customer_id")

# 4. ANÁLISE FINANCEIRA E TICKET MÉDIO POR ESTADO -----------------------------
cat("Calculando métricas financeiras...\n")

# Calculando o faturamento total de cada pedido
faturamento_pedidos <- itens %>%
  group_by(order_id) %>%
  summarise(valor_total_pedido = sum(price, na.rm = TRUE))

# Cruzando dados geográficos com os valores financeiros
geo_financeiro <- comportamento_geo %>%
  left_join(faturamento_pedidos, by = "order_id")

# Gerando o ranking final por Estado
ranking_estados <- geo_financeiro %>%
  filter(!is.na(customer_state), !is.na(valor_total_pedido)) %>%
  group_by(customer_state) %>%
  summarise(
    qtd_pedidos = n(),
    faturamento_total = sum(valor_total_pedido),
    ticket_medio = mean(valor_total_pedido)
  ) %>%
  arrange(desc(faturamento_total))

# Exibir ranking no console
print(ranking_estados)

# 5. GERAÇÃO DO MAPA DE DENSIDADE DEMOGRÁFICA ---------------------------------
cat("Gerando visualização de mapa...\n")

# Criando uma amostra de 20k pontos para renderizar o gráfico de forma leve
amostra_geo <- comportamento_geo %>% 
  filter(!is.na(lat), !is.na(lng)) %>% 
  sample_n(20000, replace = TRUE)

# Plotando o mapa com ggplot2
mapa_brasil <- ggplot(amostra_geo, aes(x = lng, y = lat)) +
  geom_point(aes(color = customer_state), alpha = 0.4, size = 0.5) +
  coord_cartesian(xlim = c(-74, -34), ylim = c(-34, 5)) +
  theme_minimal() +
  labs(title = "Distribuição Geográfica dos Pedidos",
       subtitle = "Análise de Clusters baseada em Densidade Demográfica",
       x = "Longitude", y = "Latitude") +
  theme(legend.position = "none")

# Exibir o mapa
print(mapa_brasil)

# 6. EXPORTAR O MAPA PARA IMAGEM ----------------------------------------------
# Executar comando abaixo no R se desejar salvar a imagem direto na pasta de trabalho
# ggsave("mapa_demografico_olist.png", plot = mapa_brasil, width = 10, height = 8, dpi = 300)
