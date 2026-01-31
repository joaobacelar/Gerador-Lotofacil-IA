require 'net/http'
require 'json'
require 'fileutils'

# Cria a pasta de dados, se não existir
FileUtils.mkdir_p('data')

# Busca o resultado mais recente da API da Caixa
def buscar_ultimo_resultado_caixa
  url = URI('https://servicebus2.caixa.gov.br/portaldeloterias/api/lotofacil')
  response = Net::HTTP.get(url)
  dados = JSON.parse(response)

  resultado = {
    concurso: dados['numero'],
    data: dados['dataApuracao'],
    dezenas: dados['listaDezenas'].map(&:to_i).sort
  }

  salvar_resultado(resultado)
  resultado
rescue StandardError => e
  puts "Erro ao buscar dados da Caixa: #{e.message}"
  nil
end

# Salva o resultado do concurso em JSON
def salvar_resultado(resultado)
  caminho = "data/concurso_#{resultado[:concurso]}.json"
  return if File.exist?(caminho)

  File.write(caminho, JSON.pretty_generate(resultado))
  puts "✅ Concurso #{resultado[:concurso]} salvo em #{caminho}"
end
