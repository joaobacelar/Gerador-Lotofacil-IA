require 'green_shoes'
require_relative 'inteligencia_artificial'

Shoes.app(title: "Gerador Lotofácil IA", width: 400, height: 400) do
  stack(margin: 10) do
    para "Quantos jogos deseja gerar?"
    @qtde = edit_line("5")

    button "Gerar Jogos" do
      clear do
        jogos = InteligenciaArtificial.gerar_jogos(@qtde.text.to_i)
        para "Jogos sugeridos:"
        jogos.each_with_index do |jogo, i|
          para "#{i + 1}: #{jogo.join('-')}"
        end

        button "Salvar em CSV" do
          InteligenciaArtificial.salvar_csv(jogos)
          alert "Jogos salvos com sucesso!"
        end
      end
    end
  end
end
