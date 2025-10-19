class Role < ApplicationRecord
    has_many :users
    has_many :chatroom_memberships
    has_many :chatrooms, through: :chatroom_memberships

    validates :role_name, presence: true, uniqueness: true
end
