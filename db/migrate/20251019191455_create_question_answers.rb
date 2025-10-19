class CreateQuestionAnswers < ActiveRecord::Migration[8.0]
  def change
    create_table :question_answers do |t|
      t.references :interview_question, null: false, foreign_key: true

      t.text :content, null: false
      t.integer :score, null: false, default: 0
      t.text :feedback

      t.timestamps
    end
  end
end
