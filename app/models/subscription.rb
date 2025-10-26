class Subscription < ApplicationRecord
  belongs_to :user

  validates :stripe_subscription_id, :status, presence: true

  def active?
    status == "active"
  end

  def canceled?
    status == "canceled"
  end
end
