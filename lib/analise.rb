require "json"
require "fileutils"
require_relative "caixa_api"

# Lê os últimos 10 concursos salvos na pasta data
def carregar_ultimos_resultados(limit = 10)
  arquivos = Dir["data/concurso_*.json"].sort.reverse.first(limit)

  arquivos.map do |arquivo|
    dados = JSON.parse(File.read(arquivo))
    dezenas = dados["dezenas"]
    dezenas.is_a?(Array) ? dezenas.map(&:to_i) : nil
  end.compact
end


# Frequência e atraso dos números
def frequencia_numeros(resultados, top = nil)
  todos_numeros = resultados.flatten.compact
  contagem = Hash.new(0)
  todos_numeros.each { |n| contagem[n] += 1 }

  frequentes = contagem.sort_by { |_, v| -v }.to_h
  frequentes = frequentes.first(top).to_h if top

  atraso = {}

(1..25).each do |n|
  atraso[n] = 0
  resultados.reverse.each do |jogo|
    next if jogo.nil?
    if jogo.is_a?(Array)
      unless jogo.include?(n)
        atraso[n] += 1
      else
        break
      end
    end
  end
end

  {
    frequencia: frequentes,
    atraso: atraso.sort_by { |_, v| -v }.to_h
  }
end

# Gera jogos com base nos mais frequentes
def gerar_jogos(frequentes, total_jogos = 4)
  jogos = []
  total_jogos.times do
    jogo = frequentes.keys.sample(15).sort
    jogos << jogo
  end
  jogos
end

# Filtros adicionais para análise
def aplicar_filtros(jogo)
  soma = jogo.sum
  pares = jogo.count(&:even?)
  impares = 15 - pares
  linhas = Hash.new(0)
  jogo.each { |n| linha = (n - 1) / 5 + 1; linhas[linha] += 1 }

  {
    jogo: jogo,
    soma: soma,
    pares: pares,
    impares: impares,
    linhas: linhas
  }
end

# Execução principal
buscar_ultimo_resultado_caixa
resultados = carregar_ultimos_resultados
analise = frequencia_numeros(resultados, 20)
jogos = gerar_jogos(analise[:frequencia])

puts "\n🔢 Números mais frequentes nos últimos 10 concursos:"
analise[:frequencia].each { |n, v| puts "Número #{n.to_s.rjust(2, '0')} saiu #{v}x" }

puts "\n⏱️ Números mais atrasados:"
analise[:atraso].each { |n, v| puts "Número #{n.to_s.rjust(2, '0')} está há #{v} concursos sem sair" }

puts "\n🎲 Jogos sugeridos com análise:"
resultado_final = jogos.map.with_index(1) do |jogo, i|
  info = aplicar_filtros(jogo)
  puts "Jogo #{i}: #{jogo.map { |n| n.to_s.rjust(2, '0') }.join(' ')} | Soma: #{info[:soma]} | Pares: #{info[:pares]} | Ímpares: #{info[:impares]}"
  info
end

File.write("data/analise_jogos.json", JSON.pretty_generate(resultado_final))
puts "\n📁 Análise completa salva em data/analise_jogos.json"
