class User < ApplicationRecord
  devise :omniauthable, :timeoutable, omniauth_providers: [ :google_oauth2 ]

  belongs_to :role
  has_many :attendances, dependent: :destroy
  has_many :events, through: :attendances
  has_many :messages, dependent: :destroy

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
end
