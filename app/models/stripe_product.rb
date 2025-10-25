class StripeProduct < ApplicationRecord
  validates :stripe_id, :default_price, :name, presence: true
  validates :stripe_id, uniqueness: true
  validates :currency, presence: true, format: {
    with: /\A[A-Za-z]{3}\z/, message: "must be a 3-letter ISO currency code"
  }
  validates :amount_cents, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :active, inclusion: { in: [ true, false ] }

  scope :active, -> { where(active: true) }
end
