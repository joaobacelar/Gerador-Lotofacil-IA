require 'json'
require_relative 'lib/gerador_ia'
require_relative 'lib/modelo_ia'

base_path = __dir__
caminho_concursos = File.join(base_path, 'data')
caminho_analise = File.join(base_path, 'data', 'analise_jogos.json')
caminho_saida = File.join(base_path, 'data', 'jogos_gerados_ia.json')

# 1. Gerar dados sintéticos com acertos reais
puts "\n📊 Gerando dados de treino com acertos reais..."
dados = []

500.times do
  jogo = (1..25).to_a.sample(15)
  analise = GeradorIA.analisar_jogo(jogo)
  acertos = GeradorIA.avaliar_acertos([analise], caminho_concursos)
  analise['max_acertos'] = acertos.first['max_acertos']
  dados << analise
end

File.write(caminho_analise, JSON.pretty_generate(dados))
puts "✅ Dados salvos em #{caminho_analise}"

# 2. Treinar modelo
puts "\n🧠 Treinando modelo com base nos acertos reais..."
modelo = ModeloIA.treinar_modelo(caminho_analise, caminho_concursos)

# 3. Gerar jogos com IA
quantidade = ARGV[0]&.to_i || 150
puts "\n🎰 Gerando #{quantidade} jogos com IA..."
jogos = GeradorIA.gerar_jogos(modelo, quantidade: quantidade)

# 4. Avaliar acertos
puts "\n🔍 Avaliando acertos com concursos reais..."
jogos = GeradorIA.avaliar_acertos(jogos, caminho_concursos)

# 5. Salvar resultados
File.write(caminho_saida, JSON.pretty_generate(jogos))
puts "\n✅ Jogos salvos em: #{caminho_saida}"

# 6. Mostrar os melhores
puts "\n🏆 Top 7 jogos com mais acertos:"
jogos.sort_by { |j| -(j['max_acertos'] || 0) }.first(7).each_with_index do |jogo, i|
  puts "##{i + 1}: #{jogo['jogo'].join(', ')} → Máx acertos: #{jogo['max_acertos']}"
end
