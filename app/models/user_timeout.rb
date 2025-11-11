class UserTimeout < ApplicationRecord
  belongs_to :user
  belongs_to :issuer, class_name: 'User', foreign_key: 'issued_by'

  validates :timeout_start, :timeout_end, :issued_by, presence: true
  validate :timeout_end_after_start

  scope :active, -> { where('timeout_start <= ? AND timeout_end >= ?', Time.current, Time.current) }
  scope :expired, -> { where('timeout_end < ?', Time.current) }

  def active?
    Time.current.between?(timeout_start, timeout_end)
  end

  def duration_in_minutes
    ((timeout_end - timeout_start) / 60).to_i
  end

  private

  def timeout_end_after_start
    return if timeout_end.blank? || timeout_start.blank?

    if timeout_end <= timeout_start
      errors.add(:timeout_end, 'must be after timeout start')
    end
  end
end
