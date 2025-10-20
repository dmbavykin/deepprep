class Interview < ApplicationRecord
  belongs_to :user
  has_many :practice_sessions, dependent: :destroy
  has_many :interview_questions, through: :practice_sessions

  validates :company_url, :role, :job_description, presence: true
  validates :company_url, format: URI::DEFAULT_PARSER.make_regexp(%w[https])
end
