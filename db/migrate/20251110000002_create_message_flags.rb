class CreateMessageFlags < ActiveRecord::Migration[8.0]
  def change
    create_table :message_flags do |t|
      t.references :message, null: false, foreign_key: true
      t.text :reason, null: false
      t.datetime :flagged_at, null: false
      t.bigint :reviewed_by

      t.timestamps
    end

    add_index :message_flags, :reviewed_by
    add_foreign_key :message_flags, :users, column: :reviewed_by
  end
end
