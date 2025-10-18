class CreateDirectChatroomMemberships < ActiveRecord::Migration[7.0]
  def change
    create_table :direct_chatroom_memberships do |t|
      t.references :chatroom, null: false, foreign_key: true
      t.references :user1, null: false, foreign_key: { to_table: :users }
      t.references :user2, null: false, foreign_key: { to_table: :users }
      t.timestamps
    end
  end
end