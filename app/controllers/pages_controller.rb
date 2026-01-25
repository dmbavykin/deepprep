class PagesController < ApplicationController
  def home
  end

  def pricing
    @product = StripeProduct.active.last
  end

  def privacy_policy; end

  def support
    email = current_user&.email || params.dig(:support_request, :email)
    @support_request = SupportRequest.new(email:)
  end
end
