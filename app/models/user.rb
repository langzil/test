class User < ApplicationRecord
  devise :omniauthable, :timeoutable, omniauth_providers: [ :google_oauth2 ]

  belongs_to :role
  has_many :attendances
  has_many :events, through: :attendances

  validates :email, presence: true, uniqueness: true

  def self.from_google(email:, first_name:, last_name:, uid:, avatar_url:)
    default_role = Role.find_by(role_name: "Member") || Role.first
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
end
