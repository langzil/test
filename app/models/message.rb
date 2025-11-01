class Message < ApplicationRecord
  belongs_to :chatroom
  belongs_to :user

  validates :chatroom_id, presence: true
  validates :user_id, presence: true
  validates :message_context, presence: true

  scope :recent, -> { order(created_at: :desc) }
  scope :oldest_first, -> { order(created_at: :asc) }
  scope :expired, -> { where("created_at < ?", 365.days.ago) }

  def sender_name
    user.full_name
  end

  after_create_commit -> {
    broadcast_append_to [ chatroom, :messages ], target: "#{ActionView::RecordIdentifier.dom_id(chatroom, :messages)}", partial: "messages/message", locals: { message: self }
  }

  private

  def render_message
    ApplicationController.renderer.render(
      partial: "messages/message",
      locals: { message: self }
    )
  end
end
