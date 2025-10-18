class CreateInterviewAttempts < ActiveRecord::Migration[8.0]
  def change
    create_table :interview_attempts do |t|
      t.references :interview, null: false, foreign_key: true
      t.integer :state, null: false, default: 0
      t.decimal :score, precision: 5, scale: 2
      t.integer :prompt_tokens, default: 0
      t.integer :completion_tokens, default: 0

      t.timestamps
    end
  end
end
