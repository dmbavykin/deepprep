class Interview < ApplicationRecord
  belongs_to :user
  has_many :practice_sessions
  has_many :interview_questions, through: :practice_sessions

  validates :company_url, :role, :job_description, presence: true
end
