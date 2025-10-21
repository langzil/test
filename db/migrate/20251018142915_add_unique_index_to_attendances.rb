class AddUniqueIndexToAttendances < ActiveRecord::Migration[7.0]
  def change
    # This prevents duplicate check-ins at database level (race condition protection)
    add_index :attendances, [:user_id, :event_id], unique: true, name: 'index_attendances_on_user_and_event'
  end
end