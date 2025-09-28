class UpdateEventsTable < ActiveRecord::Migration[8.0]
  def change
    # Remove old columns
    remove_column :events, :time, :string
    remove_column :events, :location, :string
    remove_column :events, :description, :string
    remove_column :events, :updated_at, :datetime

    # Add new columns
    add_column :events, :event_location, :string
    add_column :events, :event_info, :text
    add_column :events, :event_type, :string
    add_column :events, :event_start, :datetime
    add_column :events, :event_finish, :datetime
    add_column :events, :speaker_name, :string
    add_column :events, :event_points, :integer
    add_column :events, :is_public, :boolean, default: false
  end
end
