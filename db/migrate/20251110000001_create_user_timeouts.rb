class CreateUserTimeouts < ActiveRecord::Migration[8.0]
  def change
    create_table :user_timeouts do |t|
      t.references :user, null: false, foreign_key: true
      t.datetime :timeout_start, null: false
      t.datetime :timeout_end, null: false
      t.bigint :issued_by, null: false

      t.timestamps
    end

    add_index :user_timeouts, :issued_by
    add_foreign_key :user_timeouts, :users, column: :issued_by
  end
end
