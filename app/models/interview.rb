class Interview < ApplicationRecord
  belongs_to :user
  has_many :interview_attempts
  has_many :interview_questions, through: :interview_attempts
end
