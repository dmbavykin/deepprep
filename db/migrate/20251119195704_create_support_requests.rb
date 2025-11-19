class CreateSupportRequests < ActiveRecord::Migration[8.0]
  def change
    create_table :support_requests do |t|
      t.bigint :user_id, null: true
      t.integer :request_type, null: false
      t.string :email, null: false
      t.string :subject, null: false
      t.text :message, null: false
      t.integer :status, null: false, default: 0
      t.jsonb :metadata, default: {}

      t.timestamps
    end
  end
end
