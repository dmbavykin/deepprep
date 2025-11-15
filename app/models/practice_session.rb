class PracticeSession < ApplicationRecord
  belongs_to :interview
  has_many :interview_questions, dependent: :destroy
  has_one :question_answer, dependent: :destroy

  enum :state, [ :pending, :ready, :in_progress, :completed ]

  validates :prompt_tokens, :completion_tokens, numericality: { only_integer: true }

  def avg_score
    interview_questions.joins(:question_answer).sum(:score)
  end
end
