class Admin::UsersController < ApplicationController
  before_action :require_admin

  def index
    @users = User.includes(:role).order(:last_name, :first_name)
    @roles = Role.all.order(:role_name)
  end

  def update
    @user = User.find(params[:id])
    old_role = @user.role

    # Handle phone number update
    if params.key?(:phone_number)
      if @user.update(phone_number: params[:phone_number])
        redirect_to admin_users_path, notice: "Successfully updated #{@user.full_name}'s phone number."
      else
        redirect_to admin_users_path, alert: "Failed to update phone number."
      end
      return
    end

    # Handle role update
    begin
      new_role = Role.find(params[:role_id])
    rescue ActiveRecord::RecordNotFound
      redirect_to admin_users_path, alert: "Invalid role selected. Please try again."
      return
    end

    # Safety check: prevent admins from demoting themselves
    if @user == current_user && new_role.role_name != "Admin"
      redirect_to admin_users_path, alert: "You cannot remove your own admin privileges."
      return
    end

    if @user.update(role: new_role)
      # Log the role change with readable timestamp
      timestamp = Time.current.in_time_zone("Central Time (US & Canada)").strftime("%m-%d-%Y %I:%M %p")
      Rails.logger.info "ROLE CHANGE: Admin #{current_user.email} changed #{@user.email} from #{old_role.role_name} to #{new_role.role_name} at #{timestamp}"

      redirect_to admin_users_path, notice: "Successfully updated #{@user.full_name}'s role to #{new_role.role_name}."
    else
      redirect_to admin_users_path, alert: "Failed to update user role."
    end
  end

  private

  def require_admin
    unless current_user && current_user.role && current_user.role.role_name == "Admin"
      redirect_to events_path, alert: "You must be an admin to perform this action."
    end
  end
end
