class InterviewAttempt < ApplicationRecord
  belongs_to :interview

  enum :state, [ :pending, :ready, :in_progress, :completed ]
end
