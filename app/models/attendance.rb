class Attendance < ApplicationRecord
  belongs_to :event
  belongs_to :user

  validates :event_id, presence: true
  validates :user_id, presence: true
  validates :user_id, uniqueness: { scope: :event_id, message: "has already checked in for this event" }

  scope :checked_in, -> { where.not(checked_in_at: nil) }
  scope :not_checked_in, -> { where(checked_in_at: nil) }

  after_create :add_points_to_user

  def checked_in?
    checked_in_at.present?
  end

  def check_in!
    update!(checked_in_at: Time.current)
  end

  private

  def add_points_to_user
    return unless checked_in_at.present?
    user.increment!(:total_points, event.event_points)
  end
end
