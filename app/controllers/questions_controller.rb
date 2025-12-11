class QuestionsController < ApplicationController
  # 1. Permite que visitantes acessem a página e tentem criar perguntas
  skip_before_action :authenticate_user!, only: [:index, :create]

  # Diz ao Pundit: "Relaxa, eu sei o que estou fazendo no index, não precisa auditar o escopo."
  skip_after_action :verify_policy_scoped, only: :index

  def index
    skip_policy_scope
    
    if user_signed_in?
      @questions = policy_scope(Question).order(created_at: :desc)
    else
      # AVISO AO PUNDIT: "Não precisa verificar escopo aqui, é um visitante."
      skip_policy_scope
      @questions = []
    end
    @question = Question.new

    # Renderização Condicional para Turbo Frame do Chat (Widget)
    respond_to do |format|
      format.html do
        # Se for Turbo Frame, não renderiza o layout (application.html.erb)
        if turbo_frame_request?
          render layout: false
        else
          render :index
        end
      end
    end
  end

  def create
    # 2. BLOQUEIO DE VISITANTE (Guard Clause)
    if !user_signed_in? && cookies[:latinha_guest_used].present?
      flash.now[:alert] = "Limite gratuito atingido!"

      # Pular a autorização aqui também antes de retornar
      skip_authorization

      render turbo_stream: turbo_stream.replace(
        "question_form",
        partial: "questions/guest_limit_reached"
      )
      return
    end

    @question = Question.new(question_params)
    @question.user = current_user # Será nil se for visitante

    # 3. Autorização Condicional
    if user_signed_in?
      authorize @question
    else
      # AVISO AO PUNDIT: "Não precisa verificar autorização, visitante tem permissão de 1 pergunta."
      skip_authorization
    end

    if @question.save
      # Marca o cookie se for visitante
      cookies.permanent[:latinha_guest_used] = true unless user_signed_in?

      # Dispara a IA
      ChatbotJob.perform_later(@question)

      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.prepend("questions", partial: "questions/question", locals: { question: @question }),
            turbo_stream.replace("question_form", partial: "questions/form", locals: { question: Question.new })
          ]
        end
        format.html { redirect_to questions_path }
      end
    else
      # Em caso de erro, repopular a lista (e lidar com o Pundit de novo)
      if user_signed_in?
        @questions = policy_scope(Question).order(created_at: :desc)
      else
        skip_policy_scope
        @questions = []
      end
      render :index, status: :unprocessable_entity
    end
  end

  def show
    @question = Question.find(params[:id])
    authorize @question
  end

  private

  def question_params
    params.require(:question).permit(:user_question)
  end
end
