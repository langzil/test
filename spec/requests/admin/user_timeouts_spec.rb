# spec/requests/admin/user_timeouts_spec.rb
require 'rails_helper'

RSpec.describe "Admin::UserTimeouts", type: :request do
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

  describe "POST /admin/user_timeouts" do
    context "when logged in as admin" do
      before { sign_in admin_user }

      it "creates a timeout for the user" do
        expect do
          post admin_user_timeouts_path,
               params: {
                 user_id: member_user.id,
                 user_timeout: {
                   timeout_start: Time.current,
                   timeout_end: 1.hour.from_now
                 }
               }
        end.to change(UserTimeout, :count).by(1)

        expect(response).to have_http_status(:redirect)
        follow_redirect!
        expect(response.body).to include("timed out")
      end

      it "prevents creating duplicate active timeouts" do
        UserTimeout.create!(
          user: member_user,
          timeout_start: 1.hour.ago,
          timeout_end: 1.hour.from_now,
          issued_by: admin_user.id
        )

        expect do
          post admin_user_timeouts_path,
               params: {
                 user_id: member_user.id,
                 user_timeout: {
                   timeout_start: Time.current,
                   timeout_end: 2.hours.from_now
                 }
               }
        end.not_to change(UserTimeout, :count)

        expect(response).to have_http_status(:redirect)
        follow_redirect!
        expect(response.body).to include("already has an active timeout")
      end
    end

    context "when logged in as non-admin" do
      before { sign_in member_user }

      it "denies access" do
        expect do
          post admin_user_timeouts_path,
               params: {
                 user_id: member_user.id,
                 user_timeout: {
                   timeout_start: Time.current,
                   timeout_end: 1.hour.from_now
                 }
               }
        end.not_to change(UserTimeout, :count)

        expect(response).to have_http_status(:redirect)
        follow_redirect!
        expect(response.body).to include("must be an admin")
      end
    end
  end

  describe "DELETE /admin/user_timeouts/:id" do
    let!(:timeout) do
      UserTimeout.create!(
        user: member_user,
        timeout_start: 1.hour.ago,
        timeout_end: 1.hour.from_now,
        issued_by: admin_user.id
      )
    end

    context "when logged in as admin" do
      before { sign_in admin_user }

      it "removes the timeout" do
        expect do
          delete admin_user_timeout_path(timeout)
        end.to change(UserTimeout, :count).by(-1)

        expect(response).to have_http_status(:redirect)
        follow_redirect!
        expect(response.body).to include("Timeout has been removed")
      end
    end

    context "when logged in as non-admin" do
      before { sign_in member_user }

      it "denies access" do
        expect do
          delete admin_user_timeout_path(timeout)
        end.not_to change(UserTimeout, :count)

        expect(response).to have_http_status(:redirect)
        follow_redirect!
        expect(response.body).to include("must be an admin")
      end
    end
  end
end
