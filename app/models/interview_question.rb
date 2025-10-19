class InterviewQuestion < ApplicationRecord
  belongs_to :practice_session

  enum :state, %i[pending answered scoring scored]
end
