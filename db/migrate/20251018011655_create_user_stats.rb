class CreateUserStats < ActiveRecord::Migration[8.0]
  def change
    create_table :user_stats do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :total_attendances
      t.decimal :total_payments
      t.decimal :total_donations

      t.timestamps
    end
  end
end
