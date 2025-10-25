class PricesController < ApplicationController
  def index
    @product = StripeProduct.active.last
  end
end
