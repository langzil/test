class SetDefaultRoleIdForUsers < ActiveRecord::Migration[7.0]
  def change
    # Set default value for role_id
    change_column_default :users, :role_id, from: nil, to: 5
  end
end