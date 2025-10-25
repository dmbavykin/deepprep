class ChangeFeedbackToJson < ActiveRecord::Migration[8.0]
  def up
    change_column :question_answers, :feedback, :json, using: 'feedback::json', default: '{}'
  end

  def down
    change_column :question_answers, :feedback, :text
  end
end
