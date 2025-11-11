# spec/requests/admin/message_flags_spec.rb
require 'rails_helper'

RSpec.describe "Admin::MessageFlags", type: :request do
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

  let(:chatroom) { Chatroom.create!(chatroom_name: "general") }

  let(:message) do
    Message.create!(
      chatroom: chatroom,
      user: member_user,
      message_context: "Test message"
    )
  end

  let!(:pending_flag) do
    MessageFlag.create!(
      message: message,
      reason: "Inappropriate content",
      flagged_at: Time.current
    )
  end

  describe "GET /admin/message_flags" do
    context "when logged in as admin" do
      before { sign_in admin_user }

      it "displays the moderation dashboard" do
        get admin_message_flags_path
        expect(response).to have_http_status(:success)
        expect(response.body).to include("Moderation Dashboard")
      end

      it "shows pending flags" do
        get admin_message_flags_path
        expect(response.body).to include("Inappropriate content")
      end
    end

    context "when logged in as non-admin" do
      before { sign_in member_user }

      it "denies access" do
        get admin_message_flags_path
        expect(response).to have_http_status(:redirect)
        follow_redirect!
        expect(response.body).to include("must be an admin")
      end
    end
  end

  describe "PATCH /admin/message_flags/:id" do
    context "when logged in as admin" do
      before { sign_in admin_user }

      it "marks flag as reviewed" do
        expect(pending_flag.reviewed_by).to be_nil

        patch admin_message_flag_path(pending_flag)

        pending_flag.reload
        expect(pending_flag.reviewed_by).to eq(admin_user.id)
        expect(response).to have_http_status(:redirect)
        follow_redirect!
        expect(response.body).to include("marked as reviewed")
      end
    end

    context "when logged in as non-admin" do
      before { sign_in member_user }

      it "denies access" do
        patch admin_message_flag_path(pending_flag)

        expect(response).to have_http_status(:redirect)
        follow_redirect!
        expect(response.body).to include("must be an admin")

        expect(pending_flag.reload.reviewed_by).to be_nil
      end
    end
  end

  describe "DELETE /admin/message_flags/:id" do
    context "when logged in as admin" do
      before { sign_in admin_user }

      it "dismisses the flag" do
        expect do
          delete admin_message_flag_path(pending_flag)
        end.to change(MessageFlag, :count).by(-1)

        expect(response).to have_http_status(:redirect)
        follow_redirect!
        expect(response.body).to include("dismissed")
      end
    end

    context "when logged in as non-admin" do
      before { sign_in member_user }

      it "denies access" do
        expect do
          delete admin_message_flag_path(pending_flag)
        end.not_to change(MessageFlag, :count)

        expect(response).to have_http_status(:redirect)
        follow_redirect!
        expect(response.body).to include("must be an admin")
      end
    end
  end
end
