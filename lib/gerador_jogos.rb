require 'json'

def gerar_jogos(frequentes, total_jogos = 7, salvar_em: 'data/jogos_sugeridos.json')
  jogos = []
  total_jogos.times do
    jogo = frequentes.keys.sample(15).sort
    jogos << jogo
  end

  salvar_jogos(jogos, salvar_em)
  jogos
end

def salvar_jogos(jogos, caminho)
  pasta = File.dirname(caminho)
  Dir.mkdir(pasta) unless Dir.exist?(pasta)

  dados = {
    gerado_em: Time.now.strftime("%d/%m/%Y %H:%M:%S"),
    jogos: jogos
  }

  File.write(caminho, JSON.pretty_generate(dados))
end

def exibir_jogos(jogos)
  puts "\n🎲 Jogos sugeridos:"
  jogos.each_with_index do |jogo, i|
    puts "Jogo #{i + 1}: #{jogo.map { |n| n.to_s.rjust(2, '0') }.join(' ')}"
  end
end