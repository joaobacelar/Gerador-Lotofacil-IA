require "ruby-fann"
require "json"
require "csv"
require_relative "modelo_ia"
require_relative "analise"  # para usar aplicar_filtros

module InteligenciaArtificial
  DATA_DIR = File.expand_path("../../", __dir__)

  def self.carregar_concursos
    arquivos = Dir[File.join(DATA_DIR, "concurso_*.json")].sort
    arquivos.map do |arquivo|
      json = JSON.parse(File.read(arquivo))
      dezenas = json["numeros"] || []
      (1..25).map { |n| dezenas.include?(n) ? 1.0 : 0.0 } if dezenas.size == 15
    end.compact
  end

  def self.treinar_rede(concursos)
    entradas = []
    saidas = []

    (0...concursos.size - 1).each do |i|
      entradas << concursos[i]
      saidas << concursos[i + 1]
    end

    train_data = RubyFann::TrainData.new(inputs: entradas, desired_outputs: saidas)
    fann = RubyFann::Standard.new(num_inputs: 25, hidden_neurons: [ 30 ], num_outputs: 25)
    fann.train_on_data(train_data, 500, 10, 0.01)
    fann
  end

  def self.prever_jogo(fann, entrada_base, variacao: 0.05)
    entrada_mod = entrada_base.map { |v| (v + rand * variacao - variacao / 2).clamp(0.0, 1.0) }
    previsao = fann.run(entrada_mod)
    previsao.each_with_index
           .sort_by { |v, _i| -v }
           .first(15)
           .map { |_, i| i + 1 }
           .sort
  end

  # geração “pura” pela rede neural (caso ainda queira usar)
  def self.gerar_jogos(qtde = 4)
    concursos = carregar_concursos
    return [] if concursos.size < 2

    fann = treinar_rede(concursos)
    base = concursos.last
    Array.new(qtde) { prever_jogo(fann, base) }
  end

  # geração filtrada pelo modelo Random Forest (ModeloIA)
  def self.gerar_jogos_com_modelo(qtde = 4)
    concursos = carregar_concursos
    return [] if concursos.size < 2

    # treina rede neural como antes
    fann = treinar_rede(concursos)
    base = concursos.last

    # carrega modelo de Random Forest (ModeloIA)
    modelo = ModeloIA.carregar_modelo

    jogos_bons = []

    # gera muitos candidatos e filtra pelo modelo
    tentativas_max = qtde * 50  # limite de segurança
    tentativas = 0

    while jogos_bons.size < qtde && tentativas < tentativas_max
      tentativas += 1

      dezenas = prever_jogo(fann, base)    # jogo vindo da rede neural
      info = aplicar_filtros(dezenas)      # função do analise.rb

      score = ModeloIA.score_jogo(modelo, info)  # 0 ou 1

      jogos_bons << dezenas if score == 1
    end

    # fallback: se não conseguir jogos suficientes, completa com candidatos brutos
    if jogos_bons.size < qtde
      faltando = qtde - jogos_bons.size
      faltando.times do
        jogos_bons << prever_jogo(fann, base)
      end
    end

    jogos_bons
  end

  def self.salvar_csv(sugestoes, path = "sugestoes_ia.csv")
    novo = !File.exist?(path)
    CSV.open(path, "a+") do |csv|
      csv << [ "Data", "Jogo" ] if novo
      sugestoes.each do |jogo|
        csv << [ Time.now.iso8601, jogo.join("-") ]
      end
    end
  end
end
