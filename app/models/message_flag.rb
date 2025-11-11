class MessageFlag < ApplicationRecord
  belongs_to :message
  belongs_to :reviewer, class_name: 'User', foreign_key: 'reviewed_by', optional: true

  validates :reason, :flagged_at, presence: true
  validates :reason, length: { minimum: 3, maximum: 500 }

  scope :pending_review, -> { where(reviewed_by: nil) }
  scope :reviewed, -> { where.not(reviewed_by: nil) }
  scope :recent, -> { order(flagged_at: :desc) }

  def reviewed?
    reviewed_by.present?
  end

  def mark_as_reviewed(admin_user)
    update(reviewed_by: admin_user.id)
  end
end
