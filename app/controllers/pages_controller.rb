class PagesController < ApplicationController
  def home
  end

  def pricing
    @product = StripeProduct.active.last
  end

  def privacy_policy; end

  def support
    @support_request = SupportRequest.new(email: current_user&.email)
  end
end
