class UsersController < ApplicationController
  before_action :authenticate_user!

  def show
    @user = current_user
    @attendances = @user.attendances.includes(:event)
  end
end
