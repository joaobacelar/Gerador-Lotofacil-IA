class HomeController < ApplicationController
  def index
  end

  def gerar_jogo
    numeros = (1..25).to_a.sample(15).sort
    @resultado = numeros.join(" - ")
  end
end
