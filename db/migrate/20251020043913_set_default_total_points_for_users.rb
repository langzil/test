class SetDefaultTotalPointsForUsers < ActiveRecord::Migration[7.0]
  def change
    # Set default value for future users
    change_column_default :users, :total_points, from: nil, to: 0
    
    # Update existing users with nil total_points
    reversible do |dir|
      dir.up do
        User.where(total_points: nil).update_all(total_points: 0)
      end
    end
  end
end