class FixUserIdNullConstraint < ActiveRecord::Migration[7.1]
  def up
    # Comando SQL direto para o PostgreSQL
    execute "ALTER TABLE questions ALTER COLUMN user_id DROP NOT NULL;"
  end

  def down
    execute "ALTER TABLE questions ALTER COLUMN user_id SET NOT NULL;"
  end
end
