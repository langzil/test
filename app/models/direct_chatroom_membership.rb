class DirectChatroomMembership < ApplicationRecord
  belongs_to :chatroom
  belongs_to :user1
  belongs_to :user2
end
