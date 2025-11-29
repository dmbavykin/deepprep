class PracticeSession < ApplicationRecord
  QUESTIONS_AMOUNT = 8

  belongs_to :interview
  has_many :interview_questions, dependent: :destroy

  enum :state, [ :pending, :ready, :in_progress, :completed ]

  validates :prompt_tokens, :completion_tokens, numericality: { only_integer: true }

  def avg_score
    interview_questions.joins(:question_answer).sum(:score)
  end

    def questions_limit_reached?
    interview_questions.count >= QUESTIONS_AMOUNT
  end
end
