module Admin
  class MessageFlagsController < ApplicationController
    before_action :require_admin
    before_action :set_flag, only: [ :update, :destroy ]

    def index
      @pending_flags = MessageFlag.includes(:message, message: :user)
                                   .pending_review
                                   .recent
                                   .page(params[:page])
                                   .per(20)

      @reviewed_flags = MessageFlag.includes(:message, message: :user, reviewer: :role)
                                    .reviewed
                                    .recent
                                    .page(params[:page])
                                    .per(20)
    end

    def update
      # Mark flag as reviewed
      if @flag.mark_as_reviewed(current_user)
        redirect_to admin_message_flags_path, notice: "Flag has been marked as reviewed."
      else
        redirect_to admin_message_flags_path, alert: "Failed to update flag."
      end
    end

    def destroy
      # Dismiss the flag without taking action
      @flag.destroy
      redirect_to admin_message_flags_path, notice: "Flag has been dismissed."
    end

    private

    def set_flag
      @flag = MessageFlag.find(params[:id])
    end

    def require_admin
      unless current_user&.admin?
        redirect_to root_path, alert: "You must be an admin to access this page."
      end
    end
  end
end
