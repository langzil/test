# spec/requests/admin/attendances_spec.rb
require "rails_helper"

RSpec.describe "Admin::Attendances", type: :request do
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
    it "requires admin and redirects non-admins" do
      sign_in member
      get "/admin/attendances"
      expect(response).to have_http_status(:found) # 302
    end

    it "renders success for admin" do
      sign_in admin
      get "/admin/attendances"
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /admin/attendances/users/:id" do
    it "renders success for admin" do
      sign_in admin
      get "/admin/attendances/users/#{member.id}"
      expect(response).to have_http_status(:ok)
    end
  end
end
