class ChatroomMembership < ApplicationRecord
  belongs_to :role
  belongs_to :chatroom
end
