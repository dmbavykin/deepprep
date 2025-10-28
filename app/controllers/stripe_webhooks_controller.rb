class StripeWebhooksController < ApplicationController
  skip_before_action :verify_authenticity_token

  def create
    payload = request.body.read
    sig_header = request.env["HTTP_STRIPE_SIGNATURE"]
    secret = Rails.application.credentials.dig(Rails.env, :stripe, :webhook_signing_secret)

    begin
      event = Stripe::Webhook.construct_event(payload, sig_header, secret)
    rescue JSON::ParserError, Stripe::SignatureVerificationError
      return head :bad_request
    end

    case event.type
    when "customer.subscription.created", "customer.subscription.updated"
      handle_subscription(event)
    when "customer.subscription.deleted"
      handle_subscription_deleted(event.data.object)
    when "invoice.payment_failed"
      handle_payment_failed(event.data.object)
    end

    head :ok
  end

  private

  def handle_subscription(event)
    sub_id = event.data.object.id
    stripe_subscription = Stripe::Subscription.retrieve(sub_id)
    stripe_customer = Stripe::Customer.retrieve(stripe_subscription.customer)
    user = User.find_by("email = ? OR stripe_customer_id = ?", stripe_customer.email, stripe_customer.id)
    return unless user

    subscription = user.subscriptions.find_or_initialize_by(stripe_subscription_id: stripe_subscription.id)
    item = stripe_subscription.items.data.first
    subscription.assign_attributes(
      stripe_price_id: item.price.id,
      stripe_product_id: item.price.product,
      status: stripe_subscription.status,
      current_period_start: Time.at(item.current_period_start),
      current_period_end: Time.at(item.current_period_end),
      cancel_at: stripe_subscription.cancel_at && Time.at(stripe_subscription.cancel_at),
      canceled_at: stripe_subscription.canceled_at && Time.at(stripe_subscription.canceled_at)
    )
    subscription.save!
    user.update!(stripe_customer_id: stripe_customer.id) if user.stripe_customer_id.blank?
  end

  def handle_subscription_deleted(sub)
    Subscription.find_by(stripe_subscription_id: sub.id)&.
      update!(status: "canceled", canceled_at: Time.at(sub.canceled_at))
  end

  def handle_payment_failed(invoice)
    Rails.logger.warn "Payment failed for invoice #{invoice.id}"
  end
end
