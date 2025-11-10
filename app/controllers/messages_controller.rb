class MessagesController < ApplicationController
  before_action :set_chatroom
  before_action :check_user_timeout, only: [ :create ]
  before_action :check_posting_permission, only: [ :create ]
  before_action :set_message, only: [ :destroy, :flag ]

  def create
    @message = @chatroom.messages.build(message_params)
    @message.user = current_user

    if @message.save
      # Broadcast the new message to all connected users
      broadcast_message(@message)

      respond_to do |format|
        format.turbo_stream do
          # Only reset the form - broadcast handles appending the message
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

  def destroy
    # Allow users to delete their own messages OR admins to delete any message
    unless @message.user == current_user || current_user.admin?
      redirect_to chatroom_path(@chatroom), alert: "You don't have permission to delete this message."
      return
    end

    @message.destroy

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.remove(dom_id(@message))
      end
      format.html { redirect_to chatroom_path(@chatroom), notice: "Message deleted." }
    end
  end

  def flag
    # Prevent users from flagging their own messages
    if @message.user == current_user
      redirect_to chatroom_path(@chatroom), alert: "You cannot flag your own message."
      return
    end

    # Prevent admins from flagging (they can delete directly)
    if current_user.admin?
      redirect_to chatroom_path(@chatroom), alert: "Admins should delete inappropriate messages directly."
      return
    end

    # Check if user already flagged this message
    existing_flag = @message.message_flags.find_by(message_id: @message.id)
    if existing_flag
      redirect_to chatroom_path(@chatroom), alert: "This message has already been flagged."
      return
    end

    flag = @message.message_flags.build(
      reason: params[:reason] || "Inappropriate content",
      flagged_at: Time.current
    )

    if flag.save
      redirect_to chatroom_path(@chatroom), notice: "Message has been flagged for review."
    else
      redirect_to chatroom_path(@chatroom), alert: "Failed to flag message."
    end
  end

  private

  def set_chatroom
    @chatroom = Chatroom.find(params[:chatroom_id])
  end

  def set_message
    @message = @chatroom.messages.find(params[:id])
  end

  def check_user_timeout
    if current_user.timed_out?
      timeout_end = current_user.timeout_until
      respond_to do |format|
        format.html { redirect_to chatroom_path(@chatroom), alert: "You are timed out until #{timeout_end.strftime('%b %d at %I:%M %p')}." }
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            "new_message_form",
            partial: "messages/timeout_message",
            locals: { timeout_end: timeout_end }
          )
        end
      end
    end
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

  def dom_id(record, prefix = nil)
    ActionView::RecordIdentifier.dom_id(record, prefix)
  end

  def broadcast_message(message)
    # We can't broadcast with current_user context, so we'll use a simpler approach
    # The partial will need to work without current_user in broadcast context
    message.broadcast_append_to(
      [ message.chatroom, :messages ],
      target: dom_id(message.chatroom, :messages),
      partial: "messages/message",
      locals: { message: message, current_user: nil }
    )
  end
end
