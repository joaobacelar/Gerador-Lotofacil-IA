# NÃO deixe a execução “solta” rodando na carga (buscar_ultimo_resultado_caixa, puts, File.write)
# Em vez disso, use rotas para expor o que você precisa para o front.

# Rota: último resultado (você já tem)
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

# Rota: gerar jogos (usando os últimos 10 concursos e frequências)
get "/gerar_jogos" do
  content_type :json

  qtde = (params[:qtde] || 4).to_i

  # Usa os mesmos passos que você já usa no script
  resultados = carregar_ultimos_resultados
  analise    = frequencia_numeros(resultados, 20)
  jogos      = gerar_jogos(analise[:frequencia], qtde)

  # Se quiser, pode mandar também a análise de cada jogo
  analise_jogos = jogos.map { |jogo| aplicar_filtros(jogo) }

  {
    jogos: jogos,               # [[1,2,...,15], [...] ...]
    analise_jogos: analise_jogos
  }.to_json
end
