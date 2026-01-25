class FeedbackOutreachEmailJob < ApplicationJob
  queue_as :mailers

  def perform(user_id)
    user = User.find_by(id: user_id)
    return unless user

    FeedbackMailer.outreach_email(user).deliver_now
  end
end
