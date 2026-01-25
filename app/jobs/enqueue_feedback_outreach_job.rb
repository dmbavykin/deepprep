class EnqueueFeedbackOutreachJob < ApplicationJob
  queue_as :default

  def perform(limit: 200, spacing_seconds: 20)
    users = UsersEligibleForFeedbackOutreach.call(limit: limit)

    users.each_with_index do |user, idx|
      delay = (idx * spacing_seconds).seconds.from_now
      FeedbackOutreachEmailJob
        .perform_at(delay, user.id)
    end
  end
end
