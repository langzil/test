class User < ApplicationRecord
  devise :omniauthable, :timeoutable, omniauth_providers: [ :google_oauth2 ]

  belongs_to :role
  has_many :attendances
  has_many :events, through: :attendances
  has_many :messages
  has_many :chatroom_memberships
  has_many :chatrooms, through: :chatroom_memberships
  has_many :user_timeouts, dependent: :destroy
  has_many :issued_timeouts, class_name: 'UserTimeout', foreign_key: 'issued_by', dependent: :nullify
  has_many :reviewed_flags, class_name: 'MessageFlag', foreign_key: 'reviewed_by', dependent: :nullify

  validates :email, presence: true, uniqueness: true
  validates :first_name, presence: true
  validates :last_name, presence: true

  def self.from_google(email:, first_name:, last_name:, uid:, avatar_url:)
    default_role = Role.find_by(role_name: "Visitor") || Role.first
    user = find_or_initialize_by(email: email)

    user.assign_attributes(
      uid: uid,
      first_name: first_name,
      last_name: last_name,
      avatar_url: avatar_url,
      role: user.role || default_role
    )

    user.save!
    user
  end

  def full_name
    "#{first_name} #{last_name}"
  end

  def admin?
    role&.role_name == 'Admin'
  end

  def timed_out?
    user_timeouts.active.any?
  end

  def active_timeout
    user_timeouts.active.first
  end

  def timeout_until
    active_timeout&.timeout_end
  end
end
