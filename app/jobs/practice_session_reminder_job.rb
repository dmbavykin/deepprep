class PracticeSessionReminderJob < ApplicationJob
  queue_as :default

  def perform
    PracticeSession.where.not(state: :completed)
             .includes(interview: :user)
             .find_each do |ps|
      PracticeSessionMailer.reminder_email(ps.interview.user, ps).deliver_later
    end
  end
end

