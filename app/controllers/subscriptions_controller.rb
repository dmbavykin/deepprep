class SubscriptionsController < ApplicationController
  before_action :authenticate_user!

  def create
    if current_user.subscriptions.active.exists?
      redirect_to(interviews_path, alert: "You already have an active subscription") and return
    end
    payload = subscription_base_payload
    if current_user.stripe_customer_id.present?
      payload[:customer] = current_user.stripe_customer_id
      payload[:customer_update] = { name: "auto" }
    else
      payload[:customer_email] = current_user.email
    end
    session = Stripe::Checkout::Session.create(payload)

    redirect_to session.url, allow_other_host: true
  end

  def success
    session = Stripe::Checkout::Session.retrieve(params[:session_id])
    subscription = Stripe::Subscription.retrieve(session.subscription)
    item = subscription.items.data.first
    current_user.update!(stripe_customer_id: subscription.customer)

    current_user.subscriptions.create!(
      stripe_subscription_id: subscription.id,
      stripe_price_id: item.price.id,
      stripe_product_id: item.price.product,
      status: subscription.status,
      current_period_start: Time.at(item.current_period_start),
      current_period_end: Time.at(item.current_period_end),
    )
    redirect_to interviews_path, notice: "Subscription activated!"
  end

  def cancel
    Rails.logger.info params.to_unsafe_h
    redirect_to(pricing_path, alert: "You don’t have an active subscription.")
  end

  def portal
    if current_user.stripe_customer_id.blank?
      redirect_to(pricing_path, alert: "You don’t have an active subscription.") and return
    end

    session = Stripe::BillingPortal::Session.create(
      customer: current_user.stripe_customer_id,
      return_url: edit_user_registration_url
    )

    redirect_to session.url, allow_other_host: true
  end

  private

  def subscription_base_payload
    product = StripeProduct.active.last
    {
      mode: "subscription",
      # payment_method_types: ["card"],
      line_items: [ { price: product.default_price, quantity: 1 } ],
      success_url: success_subscriptions_url + "?session_id={CHECKOUT_SESSION_ID}",
      cancel_url: cancel_subscriptions_url,
      automatic_tax: { enabled: true },
      tax_id_collection: { enabled: true },
      allow_promotion_codes: true
    }
  end
end
