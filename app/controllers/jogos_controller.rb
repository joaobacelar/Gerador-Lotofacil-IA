class JogosController < ApplicationController
  def index
    # Renderiza a view com o formulário
  end

  def gerar
    qtde = params[:qtde].to_i
    jogos = InteligenciaArtificial.gerar_jogos(qtde)
    render json: { jogos: jogos }
  end
end
