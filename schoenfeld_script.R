# Cálculo de tamanho de amostra para modelo de Cox (fórmula de Schoenfeld) - preditor binário
# Utiliza apenas funções base do R - compatível com versão 4.4.1

# Parâmetros (altere conforme necessário)
HR <- 1.5               # Hazard Ratio a detectar
alpha <- 0.05           # nível de significância
power <- 0.80           # poder (1 - beta)
p_exp <- 0.5            # prevalência do preditor (ex.: 0.5 para 50%)
prop_event <- 0.30      # proporção de sujeitos que irão apresentar o evento (incidência)
R2 <- 0.0               # colinearidade: R^2 entre preditor de interesse e outros covariáveis

# Modelos a comparar (número de covariáveis)
models <- c(4, 6)

# Função que calcula eventos e N total
schoenfeld_sample <- function(HR, alpha, power, p_exp, prop_event, R2 = 0){
  z_alpha <- qnorm(1 - alpha/2)
  z_beta  <- qnorm(power)
  logHR <- log(HR)
  
  # Eventos brutos (para preditor binário)
  d_raw <- (z_alpha + z_beta)^2 / ( (logHR)^2 * p_exp * (1 - p_exp) )
  
  # Ajuste para colinearidade entre predictor e outros covariáveis
  if(R2 >= 1) stop("R2 deve ser < 1")
  d_adj <- d_raw / (1 - R2)  # fator de inflação de variância
  
  N_total <- d_adj / prop_event
  
  list(events_raw = d_raw, events_adj = d_adj, N_total = N_total)
}

# Executa com os parâmetros dados
res <- schoenfeld_sample(HR, alpha, power, p_exp, prop_event, R2)

# Mostra resultados
cat("Parâmetros:\n")
cat(sprintf(" HR = %.3f | alpha = %.3f | power = %.2f | p_exp = %.2f | prop_event = %.2f | R2 = %.2f\n\n",
            HR, alpha, power, p_exp, prop_event, R2))

cat(sprintf("Eventos (Schoenfeld, não ajustado): %.1f\n", res$events_raw))
cat(sprintf("Eventos (ajustado para colinearidade R2 = %.2f): %.1f\n", R2, res$events_adj))
cat(sprintf("Amostra total necessária (N = eventos / prop_event): %.1f\n\n", res$N_total))

# Checagem EPV (events per variable) para cada modelo
for(k in models){
  epv <- res$events_adj / k
  cat(sprintf("Modelo com %d preditores: eventos = %.1f -> EPV = %.2f\n",
              k, res$events_adj, epv))
  cat("  Recomendação EPV: mínimo prático 10 (alguns sugerem 20).\n\n")
}

