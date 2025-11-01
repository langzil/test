class MessagesController < ApplicationController
  before_action :set_chatroom

  def create
    @message = @chatroom.messages.new(message_params)
    @message.user = current_user

    if @message.save
      head :ok  # No view, Turbo Stream handled by broadcast
    else
      redirect_to @chatroom, alert: "Message failed to send."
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
