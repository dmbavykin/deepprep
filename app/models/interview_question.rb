class InterviewQuestion < ApplicationRecord
  belongs_to :practice_session
  has_one :question_answer

  enum :state, %i[pending answered scoring scored]
end
