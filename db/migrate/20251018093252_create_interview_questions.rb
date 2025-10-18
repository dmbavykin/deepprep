class CreateInterviewQuestions < ActiveRecord::Migration[8.0]
  def change
    create_table :interview_questions do |t|
      t.references :interview_attempt, null: false, foreign_key: true
      t.string :category
      t.string :difficulty
      t.string :topic
      t.text :question
      t.text :rationale

      t.timestamps
    end
  end
end
