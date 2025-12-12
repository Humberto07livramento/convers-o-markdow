# --- 1. Carregar Pacotes Necessários ---
# Para ler WORD (.docx), usamos o pacote officer
if(!require("officer")) install.packages("officer")
if(!require("rmarkdown")) install.packages("rmarkdown")
if(!require("fs")) install.packages("fs")

library(officer)
library(rmarkdown)
library(fs)

# --- 2. Configuração dos Caminhos ---
# Caminho da pasta Meus Documentos
pasta_usuario <- "C:/Users/humbertolivramento/Documents"

# Mude este nome se o seu arquivo tiver outro nome
nome_arquivo_entrada <- "ola.docx" 

# Nome do relatório final que o R vai criar
nome_arquivo_saida <- "Relatorio_Final_RNDS_Word.docx"

# Cria os caminhos completos
caminho_entrada_completo <- file.path(pasta_usuario, nome_arquivo_entrada)
caminho_saida_completo   <- file.path(pasta_usuario, nome_arquivo_saida)
arquivo_temporario_rmd   <- file.path(pasta_usuario, "temp_script_word.Rmd")

message("----------------------------------------------------------")
message(paste("1. Procurando arquivo de entrada:", nome_arquivo_entrada))
message(paste("   Na pasta:", pasta_usuario))

# --- 3. Verificação de Segurança (CRÍTICO) ---
# Se o arquivo não existir, o script PARA aqui e te avisa.
if (!file.exists(caminho_entrada_completo)) {
  stop(paste("\nERRO FATAL: O arquivo '", nome_arquivo_entrada, "' NÃO foi encontrado!\n",
             "SOLUÇÃO: Salve seu arquivo Word dentro da pasta 'Documents' com o nome correto.", sep=""))
} else {
  message("   Arquivo encontrado! Iniciando leitura...")
}

# --- 4. Extrair o texto do Word Original ---
tryCatch({
  # Ler o arquivo Word original
  doc_original <- officer::read_docx(caminho_entrada_completo)
  
  # Extrair o resumo do conteúdo (tabelas e texto)
  conteudo_word <- officer::docx_summary(doc_original)
  
  # Filtrar apenas o texto (removemos a formatação complexa para remontar depois)
  # O 'text' é a coluna que contém o que está escrito
  texto_extraido <- conteudo_word$text
  
  # Montar o cabeçalho do RMarkdown
  cabecalho <- paste0(
    "---\n",
    "title: 'Relatório Processado via R'\n",
    "date: '", Sys.Date(), "'\n",
    "output: \n",
    "  word_document:\n",
    "    toc: true\n",
    "---\n\n",
    "# Conteúdo Extraído do Arquivo Original\n\n"
  )
  
  # Junta tudo num blocão de texto (o collapse ajuda a separar parágrafos)
  conteudo_final <- paste(texto_extraido, collapse = "\n\n")
  
  # Salva o arquivo intermediário .Rmd
  writeLines(paste(cabecalho, conteudo_final), con = arquivo_temporario_rmd, useBytes = TRUE)
  
  message("2. Texto extraído do Word com sucesso.")
  
}, error = function(e) {
  stop(paste("Erro ao ler o arquivo Word. Verifique se ele não está aberto.\nErro técnico:", e$message))
})

# --- 5. Renderizar o Novo Relatório ---
message("3. Gerando o novo arquivo formatado...")

tryCatch({
  rmarkdown::render(
    input = arquivo_temporario_rmd,
    output_file = nome_arquivo_saida,
    output_dir = pasta_usuario,
    encoding = "UTF-8",
    quiet = FALSE
  )
  
  # Limpa o arquivo temporário
  if(file.exists(arquivo_temporario_rmd)) file.remove(arquivo_temporario_rmd)
  
  message("----------------------------------------------------------")
  message("SUCESSO TOTAL!")
  message(paste("Seu relatório novo está em:", caminho_saida_completo))
  message("----------------------------------------------------------")
  
}, error = function(e) {
  message("Ocorreu um erro na criação do arquivo final:")
  message(e$message)
})
})

