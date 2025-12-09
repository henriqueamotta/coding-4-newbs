class ChangeUserIdToNullableInQuestions < ActiveRecord::Migration[7.2]
  def change
    # Permite que o campo user_id em questions receba valores nulos
    change_column_null :questions, :user_id, true
  end
end
