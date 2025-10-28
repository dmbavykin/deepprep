class Subscription < ApplicationRecord
  belongs_to :user

  validates :stripe_subscription_id, :status, presence: true

  # Possible values are incomplete, incomplete_expired, trialing, active, past_due, canceled, unpaid, or paused.
  def active?
    status == "active"
  end

  def canceled?
    status == "canceled"
  end
end
