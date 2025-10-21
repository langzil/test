class Chatroom < ApplicationRecord
  has_many :chatroom_memberships, dependent: :destroy
  has_many :roles, through: :chatroom_memberships
  has_many :messages, dependent: :destroy

  validates :chatroom_name, presence: true, uniqueness: true
end
