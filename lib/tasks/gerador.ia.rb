require 'json'
require 'numo/narray'
require_relative 'modelo_ia'

module GeradorIA
  def self.analisar_jogo(numeros)
    linhas = Hash.new(0)
    soma = numeros.sum
    pares = numeros.count(&:even?)
    impares = 15 - pares

    numeros.each do |n|
      linha = ((n - 1) / 5 + 1).to_s
      linhas[linha] += 1
    end

    {
      'jogo' => numeros.sort,
      'soma' => soma,
      'pares' => pares,
      'impares' => impares,
      'linhas' => {
        '1' => linhas['1'],
        '2' => linhas['2'],
        '3' => linhas['3'],
        '4' => linhas['4'],
        '5' => linhas['5']
      }
    }
  end

  def self.gerar_jogos(modelo, quantidade: 200, minimo_score: 0.9)
    melhores_jogos = []
    tentativas = 0
    limite_tentativas = 100_000

    while melhores_jogos.size < quantidade && tentativas < limite_tentativas
      tentativas += 1
      jogo = (1..25).to_a.sample(15)
      analise = analisar_jogo(jogo)
      features = ModeloIA.preparar_features(analise)
      score = modelo.predict(Numo::DFloat[*[features]])[0]

      if score >= minimo_score &&
         analise['soma'].between?(180, 230) &&
         analise['pares'] >= 6

        unless melhores_jogos.any? { |j| j['jogo'] == analise['jogo'] }
          melhores_jogos << analise
        end
      end

      puts "Tentativa ##{tentativas} → Score: #{score.round(2)}" if tentativas % 1000 == 0
    end

    puts "⚠️ Tentativas excedidas: #{tentativas}" if tentativas >= limite_tentativas
    melhores_jogos
  end

  def self.avaliar_acertos(jogos, concursos_path)
    concursos = Dir.glob("#{concursos_path}/concurso_*.json")
                   .map { |f| JSON.parse(File.read(f)) }
                   .select { |c| c['numeros'] }

    jogos.each do |jogo|
      acertos = concursos.map do |concurso|
        (jogo['jogo'] & concurso['numeros']).size
      end

      jogo['avaliacoes'] = acertos
      jogo['max_acertos'] = acertos.max
    end

    jogos
  end
end
