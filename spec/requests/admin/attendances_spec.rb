# spec/requests/admin/attendances_spec.rb
require "rails_helper"

RSpec.describe "Admin::Attendances", type: :request do
  include Devise::Test::IntegrationHelpers  # Add this for sign_in helper

  let!(:admin_role)  { Role.find_or_create_by!(role_name: "Admin") }
  let!(:member_role) { Role.find_or_create_by!(role_name: "Member") }

  def make_user(email:, role:)
    attrs = {
      email: email,
      first_name: "Test",
      last_name:  "User",
      role: role
    }
    # For OAuth-only setups (e.g., Devise + OmniAuth Google)
    attrs[:provider]     = "google_oauth2" if User.column_names.include?("provider")
    attrs[:uid]          = SecureRandom.uuid if User.column_names.include?("uid")
    # If Devise :confirmable is enabled
    attrs[:confirmed_at] = Time.current if User.column_names.include?("confirmed_at")

    User.create!(**attrs)
  end

  let!(:admin)  { make_user(email: "admin@example.com",  role: admin_role) }
  let!(:member) { make_user(email: "member@example.com", role: member_role) }

  describe "GET /admin/attendances" do
    context "when user is not signed in" do
      it "redirects to sign in page" do
        get "/admin/attendances"
        expect(response).to have_http_status(:found) # 302
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context "when signed in as non-admin" do
      before { sign_in member }

      it "redirects non-admins" do
        get "/admin/attendances"
        expect(response).to have_http_status(:found) # 302
        expect(response).to_not redirect_to(new_user_session_path)
      end

      it "denies access with alert" do
        get "/admin/attendances"
        follow_redirect!
        expect(flash[:alert]).to be_present
      end
    end

    context "when signed in as admin" do
      before { sign_in admin }

      it "renders success for admin" do
        get "/admin/attendances"
        expect(response).to have_http_status(:ok)
      end

      it "verifies admin is signed in" do
        get "/admin/attendances"
        expect(controller.current_user).to eq(admin)
        expect(controller.current_user.role.role_name).to eq("Admin")
      end
    end
  end

  describe "GET /admin/attendances/users/:id" do
    context "when user is not signed in" do
      it "redirects to sign in page" do
        get "/admin/attendances/users/#{member.id}"
        expect(response).to have_http_status(:found)
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context "when signed in as non-admin" do
      before { sign_in member }

      it "redirects non-admins" do
        get "/admin/attendances/users/#{member.id}"
        expect(response).to have_http_status(:found)
      end
    end

    context "when signed in as admin" do
      before { sign_in admin }

      it "renders success for admin" do
        get "/admin/attendances/users/#{member.id}"
        expect(response).to have_http_status(:ok)
      end

      it "verifies admin is signed in" do
        get "/admin/attendances/users/#{member.id}"
        expect(controller.current_user).to eq(admin)
      end
    end
  end
end
