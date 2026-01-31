require_relative "lib/caixa_api"
require_relative "lib/analise"
require_relative "lib/gerador_jogos"
require "sinatra"
require "json"
require_relative "./lib/inteligencia_artificial"

get "/" do
  erb :index
end

get "/api/jogos_ia" do
  content_type :json

  qtde = (params["qtde"] || 5).to_i

  begin
    jogos = InteligenciaArtificial.gerar_jogos_com_modelo(qtde)
    { jogos: jogos }.to_json
  rescue => e
    status 500
    { erro: e.message }.to_json
  end
end


get "/gerar_jogos" do
  content_type :json

  qtde = params["qtde"].to_i
  qtde = 1 if qtde < 1

  jogos = []
  qtde.times do
    dezenas = (1..25).to_a.sample(15).sort
    jogos << dezenas
  end

  { jogos: jogos }.to_json
end

get "/ultimo_resultado" do
  content_type :json

  resultado = buscar_ultimo_resultado_caixa
  halt 500, { erro: "Não foi possível obter o último resultado" }.to_json if resultado.nil?

  {
    numero:  resultado[:concurso],
    data:    resultado[:data],
    dezenas: resultado[:dezenas].map { |n| format("%02d", n) }
  }.to_json
end

# Buscar e salvar o último resultado (uso de console)
ultimo = buscar_ultimo_resultado_caixa

get "/interface" do
  "API Lotofácil rodando com IA!"
end

get "/api/jogos_ia" do
  sugestoes = InteligenciaArtificial.gerar_jogos(5)
  InteligenciaArtificial.salvar_csv(sugestoes)
  content_type :json
  { jogos: sugestoes }.to_json
end

if ultimo
  puts "\n📅 Último concurso:"
  puts "Concurso #{ultimo[:concurso]} - Data: #{ultimo[:data]}"
  puts "Dezenas: #{ultimo[:dezenas].map { |n| n.to_s.rjust(2, '0') }.join(' ')}"

  frequentes = frequencia_numeros([ ultimo[:dezenas] ].flatten)
  puts "\n🔢 Frequência dos números neste concurso:"
  frequentes.each { |k, v| puts "Número #{k.to_s.rjust(2, '0')}: apareceu #{v}x" }

  jogos = gerar_jogos(frequentes)
  exibir_jogos(jogos)
end
