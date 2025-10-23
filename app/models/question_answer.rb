class QuestionAnswer < ApplicationRecord
  belongs_to :interview_question

  validates :content, presence: true
  validates :score, numericality: { only_integer: true, allow_nil: true }
end
