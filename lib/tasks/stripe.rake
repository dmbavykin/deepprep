namespace :stripe do
  desc "Sync products and prices"
  task sync_products: :environment do
    products = Stripe::Product.list
    puts "Amount of products found - #{products.count}"
    puts "Amount of active products found - #{products.select(&:active).count}"
    product = products.find(&:active)
    unless product
      puts "There are no active products"
      exit
    end
    puts "Next product is selected"
    puts "#{product.name} - #{product.description}"
    puts "Do you want to continue with creating/updating product and price?"
    answer = gets.chomp.downcase
    if [ "y", "yes", "yeap" ].exclude?(answer)
      exit
    end
    price = Stripe::Price.retrieve(product.default_price)
    puts "Found a price - #{price.unit_amount / 100} #{price.currency}"
    stripe_product = StripeProduct.find_or_initialize_by(stripe_id: product.id)

    stripe_product.name = product.name
    stripe_product.description = product.description
    stripe_product.default_price = product.default_price
    stripe_product.currency = price.currency
    stripe_product.amount_cents = price.unit_amount_decimal
    puts "Do you want to make it active?"
    answer = gets.chomp.downcase
    stripe_product.active = [ "y", "yes", "yeap" ].include?(answer)
    if stripe_product.persisted?
      puts "Product exists. Changes to be applied:"
      puts stripe_product.changes
    else
      puts "Creating a new product"
    end
    stripe_product.save!
  end
end
