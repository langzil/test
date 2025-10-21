class CreateChatroomMemberships < ActiveRecord::Migration[8.0]
  def change
    create_table :chatroom_memberships do |t|
      t.references :role, null: false, foreign_key: true
      t.references :chatroom, null: false, foreign_key: true

      t.timestamps
    end
  end
end
