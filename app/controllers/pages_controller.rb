class PagesController < ApplicationController
  def home
  end

  def pricing
    @product = StripeProduct.active.last
  end
end
