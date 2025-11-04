class EnsureUniqeIndexesForTurbo < ActiveRecord::Migration[8.0]
  def change
    add_index :messages, :id, unique: true, name: "index_messages_on_id" unless index_exists?(:messages, :id, unique: true)
    add_index :chatrooms, :id, unique: true, name: "index_chatrooms_on_id" unless index_exists?(:chatrooms, :id, unique: true)
  end
end
