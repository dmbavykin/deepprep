class CreateInterviewQuestions < ActiveRecord::Migration[8.0]
  def change
    create_table :interview_questions do |t|
      t.references :practice_session, null: false, foreign_key: true
      t.string :category
      t.string :difficulty
      t.string :topic
      t.text :question
      t.text :rationale
      t.integer :state, null: false, default: 0

      t.timestamps
    end
  end
end
