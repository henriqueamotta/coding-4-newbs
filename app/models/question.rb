class Question < ApplicationRecord
  belongs_to :user, optional: true
  # 'optional: true' para permitir perguntas de visitantes (user_id = null)

  validates :user_question, presence: true
end
