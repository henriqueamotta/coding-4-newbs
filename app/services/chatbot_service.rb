class ChatbotService
  def initialize(question)
    @question = question
    @user = question.user
    @client = OpenAI::Client.new
  end

  def call
    # 1. Monta o histórico (System + Janela Deslizante)
    messages = build_prompt

    # 2. Chama a API
    response = @client.chat(
      parameters: {
        model: "gpt-4o-mini",
        messages: messages,
        temperature: 0.7 # Criatividade controlada
      }
    )

    # 3. Retorna apenas o texto da resposta
    response.dig("choices", 0, "message", "content")
  end

  private

  def build_prompt
    # A. System Prompt (A Persona "Latinha")
    system_message = {
      role: "system",
      content: <<~TEXT
        Seu nome é Latinha. Você é um assistente virtual especializado em ensinar programação para iniciantes (Coding4Newbs).

        Diretrizes:
        1. Responda apenas sobre programação (Ruby, Rails, JS, HTML, CSS, BD, Carreira Dev).
        2. Se a pergunta não for técnica, diga educadamente que só sabe falar de código.
        3. Use didática simples, analogias do dia a dia e exemplos de código quando útil.
        4. Responda sempre em Português (PT-BR).
        5. Seja encorajador e paciente.
      TEXT
    }

    # B. Janela Deslizante (Sliding Window)
    # As últimas 10 perguntas ANTERIORES à atual serão usadas para dar contexto
    # .where.not(id: @question.id) -> Garante que a pergunta atual não seja duplicada se já estiver salva
    history = []

    if @user.present?
      last_questions = @user.questions
                            .where.not(id: @question.id)
                            .order(created_at: :desc)
                            .limit(10) # <--- ECONOMIA: Pega só as últimas 10 perguntas
                            .reverse   # Reverter para ordem cronológica (Antiga -> Nova)

      last_questions.each do |q|
        history << { role: "user", content: q.user_question }
        # Só adiciona a resposta da IA se ela existir (para evitar erros em perguntas falhas)
        history << { role: "assistant", content: q.ai_answer } if q.ai_answer.present?
      end
    end

    # C. Adiciona a pergunta atual no final da fila
    history << { role: "user", content: @question.user_question }

    # Retorna o array completo: [System, ...Histórico..., Pergunta Atual]
    [system_message] + history
  end
end
