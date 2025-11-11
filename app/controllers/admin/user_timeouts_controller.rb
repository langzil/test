module Admin
  class UserTimeoutsController < ApplicationController
    before_action :require_admin
    before_action :set_user, only: [ :create ]
    before_action :set_timeout, only: [ :destroy ]

    def create
      # Check if user already has an active timeout
      if @user.timed_out?
        redirect_back fallback_location: chatrooms_path, alert: "User already has an active timeout."
        return
      end

      @timeout = @user.user_timeouts.build(timeout_params)
      @timeout.issued_by = current_user.id

      if @timeout.save
        redirect_back fallback_location: chatrooms_path, notice: "User has been timed out until #{@timeout.timeout_end.strftime('%b %d at %I:%M %p')}."
      else
        redirect_back fallback_location: chatrooms_path, alert: "Failed to timeout user: #{@timeout.errors.full_messages.join(', ')}"
      end
    end

    def destroy
      @timeout.destroy
      redirect_back fallback_location: chatrooms_path, notice: "Timeout has been removed."
    end

    private

    def set_user
      @user = User.find(params[:user_id])
    end

    def set_timeout
      @timeout = UserTimeout.find(params[:id])
    end

    def require_admin
      unless current_user&.admin?
        redirect_to root_path, alert: "You must be an admin to access this page."
      end
    end

    def timeout_params
      params.require(:user_timeout).permit(:timeout_start, :timeout_end, :duration_minutes)
    end
  end
end
