class ChatroomsController < ApplicationController
  before_action :set_chatroom, only: %i[show] # %i[show edit update destroy]

  def index
    if current_user.role.role_name == "Admin"
      @chatrooms = Chatroom.where(chatroom_name: [ "general", "announcements", "alumni" ]).order(:chatroom_name)
    else
      @chatrooms = Chatroom.joins(:roles)
                          .where(roles: { id: current_user.role_id })
                          .where(chatroom_name: [ "general", "announcements", "alumni" ])
                          .distinct
                          .order(:chatroom_name)
    end
  end

  def show
    # You can preload messages or handle ActionCable streams here
    @chatroom = Chatroom.find(params[:id])
    @messages = @chatroom.messages.order(created_at: :asc)
    @message = Message.new
  end

  private

  def set_chatroom
    @chatroom = Chatroom.find(params[:id])

    unless current_user.role && @chatroom.roles.include?(current_user.role)
      redirect_to chatrooms_path, alert: "You don’t have access to that chatroom."
    end
  end
end
