FactoryBot.define do
  factory :subscription do
    association :user

    stripe_subscription_id { "sub_#{SecureRandom.hex(8)}" }
    stripe_price_id { "price_#{SecureRandom.hex(6)}" }
    stripe_product_id { "prod_#{SecureRandom.hex(6)}" }

    status { "active" }

    current_period_start { Time.current }
    current_period_end   { 1.month.from_now }

    trait :trialing do
      status { "trialing" }
      current_period_start { 2.days.ago }
      current_period_end   { 5.days.from_now }
    end

    trait :canceled do
      status { "canceled" }
      canceled_at { Time.current }
    end
  end
end
