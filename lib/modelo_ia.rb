require 'json'
require 'rumale'

module ModeloIA
  def self.treinar_modelo(caminho_analise, concursos_path)
    dados = JSON.parse(File.read(caminho_analise))

    x = []
    y = []

    dados.each do |entry|
      soma = entry['soma']
      pares = entry['pares']
      impares = entry['impares']
      linhas = {
        '1' => 0, '2' => 0, '3' => 0, '4' => 0, '5' => 0
      }.merge(entry['linhas'] || {})

      x << [
        soma.to_i,
        pares.to_i,
        impares.to_i,
        linhas['1'].to_i,
        linhas['2'].to_i,
        linhas['3'].to_i,
        linhas['4'].to_i,
        linhas['5'].to_i
      ]

      max_acertos = entry['max_acertos'].to_i
      y << (max_acertos >= 11 ? 1 : 0)
    end

    puts "Distribuição das classes:"
    puts "Score 1: #{y.count(1)}, Score 0: #{y.count(0)}"

    x = Numo::DFloat[*x]
    y = Numo::Int32[*y]

    modelo = Rumale::Ensemble::RandomForestClassifier.new(n_estimators: 50, max_depth: 5)
    modelo.fit(x, y)

    if y.count(1) > 0
      File.open('modelo.bin', 'wb') { |f| f.write(Marshal.dump(modelo)) }
      puts "✅ Modelo treinado e salvo em modelo.bin"
    else
      puts "⚠️ Nenhum jogo com score 1. Modelo não foi salvo."
    end

    modelo
  end

  def self.carregar_modelo
    if File.exist?('modelo.bin') && File.size('modelo.bin') > 0
      Marshal.load(File.read('modelo.bin'))
    else
      raise "⚠️ Arquivo modelo.bin ausente ou vazio. Treine o modelo primeiro."
    end
  end

  def self.preparar_features(jogo)
    linhas = {
      '1' => 0, '2' => 0, '3' => 0, '4' => 0, '5' => 0
    }.merge(jogo['linhas'] || {})

    [
      jogo['soma'].to_i,
      jogo['pares'].to_i,
      jogo['impares'].to_i,
      linhas['1'].to_i,
      linhas['2'].to_i,
      linhas['3'].to_i,
      linhas['4'].to_i,
      linhas['5'].to_i
    ]
  end
end
