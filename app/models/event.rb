class Event < ApplicationRecord
  EVENT_TYPES = [ "Speaker Event", "General meeting", "Social" ].freeze

  has_many :attendances
  has_many :users, through: :attendances

  # Required fields
  validates :event_name, :event_location, :event_info,
              :event_type, :event_start, :event_finish,
              :event_points, presence: true

  validates :event_type, inclusion: { in: EVENT_TYPES }
  validates :event_points, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # Speaker name required only for Speaker Event
  validates :speaker_name, presence: true, if: :speaker_event?

  def speaker_event?
    event_type == "Speaker Event"
  end

  validate :finish_after_start
  def finish_after_start
      return if event_start.blank? || event_finish.blank?
      errors.add(:event_finish, "must be after the start time") if event_finish <= event_start
  end

  def display_speaker_name
    speaker_name.present? ? speaker_name : "N/A"
  end
end
