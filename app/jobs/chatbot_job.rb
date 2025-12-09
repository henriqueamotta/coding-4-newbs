class ChatbotJob < ApplicationJob
  queue_as :default

  def perform(question)
    # 1. Chama o Service Object para obter a resposta inteligente
    # A lógica de OpenAI e histórico está encapsulada lá
    ai_response = ChatbotService.new(question).call

    # 2. Atualiza o banco de dados
    question.update(ai_answer: ai_response)

    # 3. Transmite para a tela do usuário em tempo real (Turbo Stream)
    Turbo::StreamsChannel.broadcast_update_to(
      "question_#{question.id}",
      target: "question_#{question.id}",
      partial: "questions/question",
      locals: { question: question }
    )
  rescue StandardError => e
    # Fallback simples em caso de erro na API
    question.update(ai_answer: "Desculpe, o Latinha está confuso agora. Tente novamente mais tarde. (Erro: #{e.message})")

    Turbo::StreamsChannel.broadcast_update_to(
      "question_#{question.id}",
      target: "question_#{question.id}",
      partial: "questions/question",
      locals: { question: question }
    )
  end
end
