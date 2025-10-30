class Subscription < ApplicationRecord
  belongs_to :user

  validates :stripe_subscription_id, :status, presence: true

  enum :status, {
    incomplete: "incomplete",
    incomplete_expired: "incomplete_expired",
    trialing: "trialing",
    active: "active",
    past_due: "past_due",
    canceled: "canceled",
    unpaid: "unpaid",
    paused: "paused"
  }, default: "incomplete"
end
