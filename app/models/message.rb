class Message < ApplicationRecord
  belongs_to :chatroom
  belongs_to :user
  has_many :message_flags, dependent: :destroy

  validates :chatroom_id, presence: true
  validates :user_id, presence: true
  validates :message_context, presence: true

  scope :recent, -> { order(created_at: :desc) }
  scope :oldest_first, -> { order(created_at: :asc) }
  scope :expired, -> { where("created_at < ?", 365.days.ago) }
  scope :flagged, -> { joins(:message_flags).distinct }

  def sender_name
    user.full_name
  end

  def flagged?
    message_flags.any?
  end

  def pending_flags_count
    message_flags.pending_review.count
  end
end
