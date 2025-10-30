require 'rails_helper'

RSpec.describe "Messages", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { User.create!(
      email: "admin@example.com",
      uid: "admin_uid_123",
      first_name: "Admin",
      last_name: "User",
      role: Role.find_or_create_by!(role_name: "Admin")) }

  let!(:chatroom) {
    Chatroom.create!(chatroom_name: "General").tap do |c|
      c.roles << user.role
    end
  }

  before { sign_in user }

  describe "POST /chatrooms/:chatroom_id/messages" do
    it "creates a message successfully" do
      post chatroom_messages_path(chatroom),
           params: { message: { message_context: "Hello world" } }

      expect(response).to have_http_status(:redirect)
      follow_redirect!
      expect(response).to have_http_status(:success)
    end
  end
end
