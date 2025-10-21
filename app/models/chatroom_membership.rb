class ChatroomMembership < ApplicationRecord
  belongs_to :role
  belongs_to :chatroom

  validates :role_id, presence: true
  validates :chatroom_id, presence: true
  validates :role_id, uniqueness: { scope: :chatroom_id, message: "user already has access to this chatroom" }
end
