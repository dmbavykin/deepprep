class CreateInterviews < ActiveRecord::Migration[8.0]
  def change
    create_table :interviews do |t|
      t.references :user, null: false, foreign_key: true
      t.string :company_url
      t.string :role
      t.text :job_description

      t.timestamps
    end
  end
end
