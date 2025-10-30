require 'rails_helper'

RSpec.describe "Chatrooms", type: :request do
  include Devise::Test::IntegrationHelpers
  let(:user) { User.create!(
      email: "admin@example.com",
      uid: "admin_uid_123",
      first_name: "Admin",
      last_name: "User",
      role: Role.find_or_create_by!(role_name: "Admin")) }

  before { sign_in user }
  let!(:chatroom) {
    Chatroom.create!(chatroom_name: "General").tap do |c|
      c.roles << user.role
    end
  }

  describe "GET /index" do
    it "returns http success" do
      get chatrooms_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /show" do
    it "returns http success" do
      get chatroom_path(chatroom)
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /new" do
    it "returns http success" do
      get new_chatroom_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /create" do
    it "creates a chatroom and redirects" do
      post chatrooms_path, params: {
        chatroom: {
          chatroom_name: "New Chat",
          role_ids: [ user.role.id ]  # Include role_ids
        }
      }
      expect(response).to have_http_status(:redirect)
      follow_redirect!
      expect(response).to have_http_status(:success)
    end
  end
end
