class SubscriptionsController < ApplicationController
  before_action :authenticate_user!

  def create
    product = StripeProduct.active.last
    session = Stripe::Checkout::Session.create(
      mode: "subscription",
      # payment_method_types: ["card"],
      line_items: [ { price: product.default_price, quantity: 1 } ],
      success_url: success_subscriptions_url + "?session_id={CHECKOUT_SESSION_ID}",
      cancel_url: cancel_subscriptions_url,
      automatic_tax: { enabled: true },
      customer_email: current_user.email,
      tax_id_collection: { enabled: true },
      allow_promotion_codes: true
    )

    redirect_to session.url, allow_other_host: true
  end

  def success
    Rails.logger.info params.to_unsafe_h
    binding.pry
  end

  def cancel
    Rails.logger.info params.to_unsafe_h
    binding.pry
  end
end
