class InterviewAttempt < ApplicationRecord
  belongs_to :interview

  enum :state, [ :ready, :in_progress, :complete ]
end
