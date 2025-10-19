class CreateNotifications < ActiveRecord::Migration[8.0]
  def change
    create_table :notifications do |t|
      t.string :notification_title
      t.text :notification_content
      t.references :role, null: false, foreign_key: true

      t.timestamps
    end
  end
end
