class CreateStripeProducts < ActiveRecord::Migration[8.0]
  def change
    create_table :stripe_products do |t|
      t.string :stripe_id, null: false, index: { unique: true }
      t.string :default_price, null: false
      t.string :name, null: false
      t.text :description
      t.string :currency, default: "USD"
      t.integer :amount_cents
      t.boolean :active, default: false, null: false

      t.timestamps
    end
  end
end
