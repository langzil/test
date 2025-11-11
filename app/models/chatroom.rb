class Chatroom < ApplicationRecord
  has_many :chatroom_memberships, dependent: :destroy, validate: false
  has_many :roles, through: :chatroom_memberships
  has_many :messages, dependent: :destroy

  validates :chatroom_name, presence: true, uniqueness: true

  def to_s
    chatroom_name
  end

  # Check if chatroom is announcements only
  def announcements_only?
    chatroom_name == "announcements"
  end

  # Check if user can post in this chatroom
  def user_can_post?(user)
    return false unless user

    # In announcements chatroom, only admins can post
    if announcements_only?
      user.role&.role_name == "Admin"
    else
      # In all other chatrooms, anyone with access can post
      true
    end
  end

  # Get display name for chatroom
  def display_name
    chatroom_name.capitalize
  end
end
