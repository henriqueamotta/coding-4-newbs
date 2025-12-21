class ForceUserIdNullableInQuestions < ActiveRecord::Migration[7.1]
  def change
    # Faz a coluna user_id na tabela questions aceitar valores nulos
    change_column_null :questions, :user_id, true
  end
end
