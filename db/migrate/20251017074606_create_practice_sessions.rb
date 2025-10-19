class CreatePracticeSessions < ActiveRecord::Migration[8.0]
  def change
    create_table :practice_sessions do |t|
      t.references :interview, null: false, foreign_key: true
      t.integer :state, null: false, default: 0
      t.integer :score, limit: 1
      t.integer :prompt_tokens, default: 0, null: false
      t.integer :completion_tokens, default: 0, null: false

      t.timestamps
    end
  end
end
