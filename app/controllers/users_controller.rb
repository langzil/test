class UsersController < ApplicationController
  before_action :authenticate_user!

  def show
    @user = current_user
    @attendances = @user.attendances.includes(:event)
  end

  def update_phone
    @user = current_user 
    
    if @user.update(phone_number: params[:phone_number])
      flash[:notice] = "Phone number updated successfully."
      redirect_to user_profile_path
    else
      flash[:alert] = "Failed to update phone number."
      redirect_to user_profile_path
    end
  end
end
