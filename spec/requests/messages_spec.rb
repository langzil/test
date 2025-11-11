require 'rails_helper'

RSpec.describe "Messages", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:admin_role) { Role.find_or_create_by!(role_name: "Admin") }
  let(:member_role) { Role.find_or_create_by!(role_name: "Member") }

  let(:admin_user) do
    User.create!(
      email: "admin@example.com",
      uid: "admin_uid_123",
      first_name: "Admin",
      last_name: "User",
      role: admin_role
    )
  end

  let(:member_user) do
    User.create!(
      email: "member@example.com",
      uid: "member_uid_456",
      first_name: "Member",
      last_name: "User",
      role: member_role
    )
  end

  let!(:chatroom) do
    Chatroom.create!(chatroom_name: "general").tap do |c|
      c.roles << admin_role
      c.roles << member_role
    end
  end

  let!(:message) do
    Message.create!(
      chatroom: chatroom,
      user: member_user,
      message_context: "Test message"
    )
  end

  describe "POST /chatrooms/:chatroom_id/messages" do
    before { sign_in admin_user }

    it "creates a message successfully" do
      post chatroom_messages_path(chatroom),
           params: { message: { message_context: "Hello world" } }

      expect(response).to have_http_status(:redirect)
      follow_redirect!
      expect(response).to have_http_status(:success)
    end

    context "when user is timed out" do
      before do
        UserTimeout.create!(
          user: admin_user,
          timeout_start: 1.hour.ago,
          timeout_end: 1.hour.from_now,
          issued_by: admin_user.id
        )
      end

      it "prevents message creation" do
        post chatroom_messages_path(chatroom),
             params: { message: { message_context: "Test" } }

        expect(response).to have_http_status(:redirect)
        follow_redirect!
        expect(response.body).to include("timed out")
      end
    end
  end

  describe "DELETE /chatrooms/:chatroom_id/messages/:id" do
    context "when user is the message owner" do
      before { sign_in member_user }

      it "allows user to delete their own message" do
        expect do
          delete chatroom_message_path(chatroom, message)
        end.to change(Message, :count).by(-1)

        expect(response).to have_http_status(:redirect)
      end
    end

    context "when user is an admin" do
      before { sign_in admin_user }

      it "allows admin to delete any message" do
        expect do
          delete chatroom_message_path(chatroom, message)
        end.to change(Message, :count).by(-1)

        expect(response).to have_http_status(:redirect)
      end
    end

    context "when user is not the message owner or admin" do
      let(:other_user) do
        User.create!(
          email: "other@example.com",
          uid: "other_uid_789",
          first_name: "Other",
          last_name: "User",
          role: member_role
        )
      end

      before { sign_in other_user }

      it "prevents deletion" do
        expect do
          delete chatroom_message_path(chatroom, message)
        end.not_to change(Message, :count)

        expect(response).to have_http_status(:redirect)
        follow_redirect!
        # Match both regular and HTML-encoded apostrophe
        expect(response.body).to match(/don["'']t have permission|don&#39;t have permission/)
      end
    end
  end

  describe "POST /chatrooms/:chatroom_id/messages/:id/flag" do
    let(:other_user) do
      User.create!(
        email: "other@example.com",
        uid: "other_uid_789",
        first_name: "Other",
        last_name: "User",
        role: member_role
      )
    end

    before { sign_in other_user }

    it "allows user to flag another user's message" do
      expect do
        post flag_chatroom_message_path(chatroom, message)
      end.to change(MessageFlag, :count).by(1)

      expect(response).to have_http_status(:redirect)
      follow_redirect!
      expect(response.body).to include("flagged for review")
    end

    context "when trying to flag own message" do
      before { sign_in member_user }

      it "prevents flagging" do
        expect do
          post flag_chatroom_message_path(chatroom, message)
        end.not_to change(MessageFlag, :count)

        expect(response).to have_http_status(:redirect)
        follow_redirect!
        expect(response.body).to include("cannot flag your own message")
      end
    end

    context "when admin tries to flag" do
      before { sign_in admin_user }

      it "prevents flagging" do
        expect do
          post flag_chatroom_message_path(chatroom, message)
        end.not_to change(MessageFlag, :count)

        expect(response).to have_http_status(:redirect)
        follow_redirect!
        expect(response.body).to include("Admins should delete")
      end
    end

    context "when message is already flagged" do
      before do
        MessageFlag.create!(
          message: message,
          reason: "Already flagged",
          flagged_at: Time.current
        )
      end

      it "prevents duplicate flagging" do
        expect do
          post flag_chatroom_message_path(chatroom, message)
        end.not_to change(MessageFlag, :count)

        expect(response).to have_http_status(:redirect)
        follow_redirect!
        expect(response.body).to include("already been flagged")
      end
    end
  end
end
