defmodule SecretBot do
  use Nostrum.Consumer

  alias Nostrum.Api

  def handle_event({:MESSAGE_CREATE, msg, _ws_state}) do
    if msg.author && !msg.author.bot do
      processar_mensagem(msg)
    end
  end

  def handle_event(_), do: :ignore

  defp processar_mensagem(msg) do
    cond do
      msg.content == "!fato" ->
        comando_fato(msg.channel_id)

      String.starts_with?(msg.content, "!cep ") ->
        cep = String.replace(msg.content, "!cep ", "") |> String.trim()
        comando_cep(msg.channel_id, cep)

      String.starts_with?(msg.content, "!idade ") ->
        nome = String.replace(msg.content, "!idade ", "") |> String.trim()
        comando_idade(msg.channel_id, nome)

      String.starts_with?(msg.content, "!piada ") ->
        resto = String.replace(msg.content, "!piada ", "")
        params = String.split(resto, " ")

        if length(params) == 2 do
          [categoria, tipo] = params
          categoria = String.downcase(categoria)
          tipo = String.downcase(tipo)
          comando_piada(msg.channel_id, categoria, tipo)
        else
          Api.Message.create(msg.channel_id, "❌ Uso correto: `!piada programming any`")
        end

      String.starts_with?(msg.content, "!crypto ") ->
        resto = String.replace(msg.content, "!crypto ", "")
        params = String.split(resto, " ")

        if length(params) == 2 do
          [moeda, vs_moeda] = params
          moeda = String.downcase(moeda)
          vs_moeda = String.downcase(vs_moeda)
          comando_crypto(msg.channel_id, moeda, vs_moeda)
        else
          Api.Message.create(msg.channel_id, "❌ Uso correto: `!crypto bitcoin brl`")
        end

      true ->
        :ignore
    end
  end

  defp comando_fato(channel_id) do
    url = "https://uselessfacts.jsph.pl/api/v2/facts/random?language=en"

    case Req.get(url) do
      {:ok, %{status: 200, body: body}} ->
        fato = body["text"]
        Api.Message.create(channel_id, "💡 **Fato Inútil:** #{fato}")

      _ ->
        Api.Message.create(channel_id, "❌ Erro ao buscar um fato.")
    end
  end

  defp comando_cep(channel_id, cep) do
    url = "https://viacep.com.br/ws/#{cep}/json/"

    case Req.get(url) do
      {:ok, %{status: 200, body: %{"erro" => true}}} ->
        Api.Message.create(channel_id, "❌ CEP não encontrado.")

      {:ok, %{status: 200, body: body}} ->
        resposta = """
        📦 **Consulta CEP:** #{body["cep"]}
        📍 #{body["logradouro"]}
        🏘️ Bairro: #{body["bairro"]}
        🏙️ #{body["localidade"]} - #{body["uf"]}
        """

        Api.Message.create(channel_id, resposta)

      _ ->
        Api.Message.create(channel_id, "❌ CEP inválido ou erro na API.")
    end
  end

  defp comando_idade(channel_id, nome) do
    url = "https://api.agify.io/?name=#{nome}"

    case Req.get(url) do
      {:ok, %{status: 200, body: %{"age" => nil}}} ->
        Api.Message.create(channel_id, "🤔 Não consegui adivinhar a idade para '#{nome}'.")

      {:ok, %{status: 200, body: body}} ->
        idade = body["age"]
        nome_capitalizado = String.capitalize(body["name"])

        Api.Message.create(
          channel_id,
          "🎂 Eu chuto que #{nome_capitalizado} tem **#{idade} anos**."
        )

      _ ->
        Api.Message.create(channel_id, "❌ Erro ao consultar a API.")
    end
  end

  defp comando_piada(channel_id, categoria, tipo) do
    url = "https://v2.jokeapi.dev/joke/#{categoria}?type=#{tipo}"

    case Req.get(url) do
      {:ok, %{status: 200, body: %{"type" => "single", "joke" => piada}}} ->
        Api.Message.create(channel_id, "😂 **Piada:**\n#{piada}")

      {:ok,
       %{status: 200, body: %{"type" => "twopart", "setup" => setup, "delivery" => delivery}}} ->
        Api.Message.create(channel_id, "😂 **Piada:**\n#{setup}\n\n**→** #{delivery}")

      {:ok, %{status: 200, body: %{"error" => true}}} ->
        mensagem = """
        ❌ Categoria ou tipo inválido.
        **Categorias:** programming, misc, dark, pun
        **Tipos:** single, twopart, any
        """

        Api.Message.create(channel_id, mensagem)

      _ ->
        Api.Message.create(channel_id, "❌ Erro ao buscar piada.")
    end
  end

  defp comando_crypto(channel_id, moeda, vs_moeda) do
    url = "https://api.coingecko.com/api/v3/simple/price?ids=#{moeda}&vs_currencies=#{vs_moeda}"

    case Req.get(url) do
      {:ok, %{status: 200, body: body}} ->
        preco = get_in(body, [moeda, vs_moeda])

        if preco do
          moeda_upper = String.upcase(moeda)
          vs_upper = String.upcase(vs_moeda)

          Api.Message.create(
            channel_id,
            "💰 O preço de **#{moeda_upper}** é **#{preco} #{vs_upper}**"
          )
        else
          Api.Message.create(
            channel_id,
            "❌ Moeda não encontrada. Use nomes como: bitcoin, ethereum"
          )
        end

      _ ->
        Api.Message.create(channel_id, "❌ Erro ao consultar a API.")
    end
  end
end
