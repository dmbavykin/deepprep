class PracticeSession < ApplicationRecord
  belongs_to :interview
  has_many :interview_questions

  enum :state, [ :pending, :ready, :in_progress, :completed ]

  validates :prompt_tokens, :completion_tokens, numericality: { only_integer: true }
end
