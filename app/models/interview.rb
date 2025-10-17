class Interview < ApplicationRecord
  belongs_to :user
  has_many :interview_attempts
end
