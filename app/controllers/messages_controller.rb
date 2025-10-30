class MessagesController < ApplicationController
  before_action :set_chatroom

  def create
    @message = @chatroom.messages.build(message_params)
    @message.user = current_user

    if @message.save
      @messages = @chatroom.messages.order(created_at: :asc)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to @chatroom }
      end
    else
      @messages = @chatroom.messages.order(created_at: :asc)
      render "chatrooms/show", status: :unprocessable_entity
    end
  end

  private

  def set_chatroom
    @chatroom = Chatroom.find(params[:chatroom_id])
  end

  def message_params
    params.require(:message).permit(:message_context)
  end
end
