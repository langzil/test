class ChatroomsController < ApplicationController
  before_action :set_chatroom, only: %i[show] # %i[show edit update destroy]
  before_action :require_admin!, only: %i[new create destroy]

  def index
    if current_user.role.role_name == "Admin"
      @chatrooms = Chatroom.all
    else
      @chatrooms = Chatroom.joins(:roles).where(roles: { id: current_user.role_id })
    end
  end

  def show
    # You can preload messages or handle ActionCable streams here
    @chatroom = Chatroom.find(params[:id])
    @messages = @chatroom.messages.order(created_at: :asc)
    @message = Message.new
  end

  def new
    @chatroom = Chatroom.new
    @roles = Role.all
  end

  def create
     @chatroom = Chatroom.new(chatroom_params)
    if @chatroom.save
      # assign selected roles to chatroom
      @chatroom.role_ids = params[:chatroom][:role_ids] if params[:chatroom][:role_ids].present?
      redirect_to @chatroom, notice: "Chatroom created successfully."
    else
      @roles = Role.all
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @chatroom = Chatroom.find(params[:id])
    @chatroom.destroy
    redirect_to chatrooms_path, notice: "Chatroom deleted successfully."
  end



  private

  def require_admin!
    unless current_user.role&.role_name == "Admin"
      redirect_to chatrooms_path, alert: "You are not authorized to perform this action."
    end
  end

  def set_chatroom
    @chatroom = Chatroom.find(params[:id])

    unless current_user.role && @chatroom.roles.include?(current_user.role)
      redirect_to chatrooms_path, alert: "You don’t have access to that chatroom."
    end
  end


  def chatroom_params
    params.require(:chatroom).permit(:chatroom_name, role_ids: [])
  end
end
