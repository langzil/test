class Message < ApplicationRecord
  belongs_to :chatroom
  belongs_to :user

  validates :chatroom_id, presence: true
  validates :user_id, presence: true
  validates :message_context, presence: true

  scope :recent, -> { order(created_at: :desc) }
  scope :oldest_first, -> { order(created_at: :asc) }

  def sender_name
    user.full_name
  end
end
