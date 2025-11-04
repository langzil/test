class MessagesController < ApplicationController
  before_action :set_chatroom
  before_action :check_posting_permission, only: [ :create ]

  def create
    @message = @chatroom.messages.build(message_params)
    @message.user = current_user

    if @message.save
      respond_to do |format|
        format.turbo_stream do
          # Only reset the form - ActionCable broadcast handles appending the message
          render turbo_stream: turbo_stream.update(
            "new_message_form",
            partial: "messages/form",
            locals: { chatroom: @chatroom, message: Message.new }
          )
        end
        format.html { redirect_to chatroom_path(@chatroom) }
      end
    else
      respond_to do |format|
        format.html { redirect_to chatroom_path(@chatroom), alert: "Message failed to send." }
        format.turbo_stream { render turbo_stream: turbo_stream.replace("error", partial: "shared/error", locals: { errors: @message.errors.full_messages }) }
      end
    end
  end

  private

  def set_chatroom
    @chatroom = Chatroom.find(params[:chatroom_id])
  end

  def check_posting_permission
    unless @chatroom.user_can_post?(current_user)
      respond_to do |format|
        format.html { redirect_to chatroom_path(@chatroom), alert: "You don't have permission to post in this chatroom." }
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            "new_message_form",
            partial: "messages/permission_denied"
          )
        end
      end
    end
  end

  def message_params
    params.require(:message).permit(:message_context)
  end
end
