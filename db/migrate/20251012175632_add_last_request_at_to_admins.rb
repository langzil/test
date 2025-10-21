class AddLastRequestAtToAdmins < ActiveRecord::Migration[8.0]
  def change
    add_column :admins, :last_request_at, :datetime
  end
end
