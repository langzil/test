class Event < ApplicationRecord
  EVENT_TYPES = [ "Speaker Event", "General meeting", "Social" ].freeze

  has_many :attendances, dependent: :destroy
  has_many :users, through: :attendances

  # Required fields
  validates :event_name, :event_location, :event_info,
            :event_type, :event_start, :event_finish,
            :event_points, presence: true
  validates :event_type, inclusion: { in: EVENT_TYPES }
  validates :event_points, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :speaker_name, presence: true, if: :speaker_event?

  validate :finish_after_start

  def speaker_event?
    event_type == "Speaker Event"
  end

  def finish_after_start
    return if event_start.blank? || event_finish.blank?
    errors.add(:event_finish, "must be after the start time") if event_finish <= event_start
  end

  def display_speaker_name
    speaker_name.present? ? speaker_name : "N/A"
  end

  # Check if event is currently active (between start and finish times)
  def active?
    now = Time.current
    event_start.present? && event_finish.present? && now >= event_start && now <= event_finish
  end

  # Check if user can check in to this event based on role and event settings
  def can_check_in?(user)
    return false unless user
    return false unless active?

    role_name = user.role&.role_name

    # Public events: Member, Admin can check in
    # Alumni can check in ONLY if not a Social Event
    if is_public?
      return true if [ "Member", "Admin" ].include?(role_name)
      return true if role_name == "Alumni" && event_type != "Social"
      return false
    end

    # Private events: Only Member and Admin can check in
    [ "Member", "Admin" ].include?(role_name)
  end

  # Check if user is already checked in
  def user_checked_in?(user)
    return false unless user
    attendances.exists?(user_id: user.id, checked_in_at: nil..Float::INFINITY)
  end
end
