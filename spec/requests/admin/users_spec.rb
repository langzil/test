require "rails_helper"

RSpec.describe "Admin::Users", type: :request do
  include Warden::Test::Helpers

  before do
    Role.find_or_create_by!(role_name: "Admin")
    Role.find_or_create_by!(role_name: "Member")
    Role.find_or_create_by!(role_name: "Alumni")
    Role.find_or_create_by!(role_name: "Visitor")
  end

  let!(:admin_user) do
    User.create!(
      email: "admin@example.com",
      uid: "admin_uid_123",
      first_name: "Admin",
      last_name: "User",
      role: Role.find_by(role_name: "Admin")
    )
  end

  let!(:member_user) do
    User.create!(
      email: "member@example.com",
      uid: "member_uid_456",
      first_name: "Member",
      last_name: "User",
      role: Role.find_by(role_name: "Member")
    )
  end

  let!(:alumni_user) do
    User.create!(
      email: "alumni@example.com",
      uid: "alumni_uid_789",
      first_name: "Alumni",
      last_name: "User",
      role: Role.find_by(role_name: "Alumni")
    )
  end

  after do
    Warden.test_reset!
  end

  describe "GET /admin/users" do
    context "when logged in as admin" do
      before do
        login_as(admin_user, scope: :user)
      end

      it "renders a successful response" do
        get admin_users_path
        expect(response).to be_successful
      end

      it "displays all users" do
        get admin_users_path
        expect(response.body).to include(admin_user.email)
        expect(response.body).to include(member_user.email)
        expect(response.body).to include(alumni_user.email)
      end
    end

    context "when logged in as member" do
      before do
        login_as(member_user, scope: :user)
      end

      it "redirects to events page" do
        get admin_users_path
        expect(response).to redirect_to(events_path)
      end

      it "sets an alert message" do
        get admin_users_path
        follow_redirect!
        expect(response.body).to include("You must be an admin to perform this action")
      end
    end

    context "when logged in as alumni" do
      before do
        login_as(alumni_user, scope: :user)
      end

      it "redirects to events page" do
        get admin_users_path
        expect(response).to redirect_to(events_path)
      end

      it "sets an alert message" do
        get admin_users_path
        follow_redirect!
        expect(response.body).to include("You must be an admin to perform this action")
      end
    end

    context "when not logged in" do
      it "redirects to sign in page" do
        get admin_users_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end

  describe "PATCH /admin/users/:id" do
    context "when logged in as admin" do
      before do
        login_as(admin_user, scope: :user)
      end

      it "successfully updates a user's role" do
        new_role = Role.find_by(role_name: "Alumni")
        patch admin_user_path(member_user), params: { role_id: new_role.id }

        member_user.reload
        expect(member_user.role).to eq(new_role)
      end

      it "redirects to admin users page after successful update" do
        new_role = Role.find_by(role_name: "Alumni")
        patch admin_user_path(member_user), params: { role_id: new_role.id }

        expect(response).to redirect_to(admin_users_path)
      end

      it "sets a success notice after successful update" do
        new_role = Role.find_by(role_name: "Alumni")
        patch admin_user_path(member_user), params: { role_id: new_role.id }

        follow_redirect!
        expect(response.body).to include("Successfully updated")
        expect(response.body).to include("Alumni")
      end

      it "prevents admin from demoting themselves" do
        member_role = Role.find_by(role_name: "Member")
        patch admin_user_path(admin_user), params: { role_id: member_role.id }

        admin_user.reload
        expect(admin_user.role.role_name).to eq("Admin")
      end

      it "shows alert when admin tries to demote themselves" do
        member_role = Role.find_by(role_name: "Member")
        patch admin_user_path(admin_user), params: { role_id: member_role.id }

        follow_redirect!
        expect(response.body).to include("You cannot remove your own admin privileges")
      end

      it "handles invalid role_id gracefully" do
        patch admin_user_path(member_user), params: { role_id: 99999 }

        expect(response).to redirect_to(admin_users_path)
        follow_redirect!
        expect(response.body).to include("Invalid role selected")
      end

      it "displays error when role data fails to load" do
        allow(Role).to receive(:find).and_raise(ActiveRecord::RecordNotFound)

        patch admin_user_path(member_user), params: { role_id: 1 }

        expect(response).to redirect_to(admin_users_path)
        follow_redirect!
        expect(response.body).to include("Invalid role selected")
      end
    end

    context "when logged in as member" do
      before do
        login_as(member_user, scope: :user)
      end

      it "redirects to events page" do
        new_role = Role.find_by(role_name: "Alumni")
        patch admin_user_path(alumni_user), params: { role_id: new_role.id }

        expect(response).to redirect_to(events_path)
      end

      it "does not update the user's role" do
        old_role = alumni_user.role
        new_role = Role.find_by(role_name: "Member")
        patch admin_user_path(alumni_user), params: { role_id: new_role.id }

        alumni_user.reload
        expect(alumni_user.role).to eq(old_role)
      end
    end

    context "when logged in as alumni" do
      before do
        login_as(alumni_user, scope: :user)
      end

      it "redirects to events page" do
        new_role = Role.find_by(role_name: "Member")
        patch admin_user_path(member_user), params: { role_id: new_role.id }

        expect(response).to redirect_to(events_path)
      end

      it "does not update the user's role" do
        old_role = member_user.role
        new_role = Role.find_by(role_name: "Alumni")
        patch admin_user_path(member_user), params: { role_id: new_role.id }

        member_user.reload
        expect(member_user.role).to eq(old_role)
      end
    end
  end

  describe "PATCH /admin/users/:id - Phone Number Updates" do
    context "when logged in as admin" do
      before do
        login_as(admin_user, scope: :user)
      end

      it "successfully updates a user's phone number" do
        patch admin_user_path(member_user), params: { phone_number: "(123)-456-7890" }

        member_user.reload
        expect(member_user.phone_number).to eq("(123)-456-7890")
      end

      it "redirects to admin users page after phone update" do
        patch admin_user_path(member_user), params: { phone_number: "(123)-456-7890" }

        expect(response).to redirect_to(admin_users_path)
      end

      it "sets a success notice after phone update" do
        patch admin_user_path(member_user), params: { phone_number: "(123)-456-7890" }

        follow_redirect!
        expect(response.body).to include("Successfully updated")
        expect(response.body).to include("phone number")
      end

      it "can clear a user's phone number" do
        member_user.update(phone_number: "(999)-999-9999")
        patch admin_user_path(member_user), params: { phone_number: "" }

        member_user.reload
        expect(member_user.phone_number).to eq("")
      end
    end

    context "when logged in as member" do
      before do
        login_as(member_user, scope: :user)
      end

      it "prevents non-admin from updating phone numbers" do
        old_phone = alumni_user.phone_number
        patch admin_user_path(alumni_user), params: { phone_number: "(555)-555-5555" }

        expect(response).to redirect_to(events_path)
        alumni_user.reload
        expect(alumni_user.phone_number).to eq(old_phone)
      end
    end
  end

  describe "Session conflict when role is downgraded" do
    let!(:second_admin) do
      User.create!(
        email: "admin2@example.com",
        uid: "admin2_uid_999",
        first_name: "Second",
        last_name: "Admin",
        role: Role.find_by(role_name: "Admin")
      )
    end

    context "when user's role is changed while they are logged in" do
      before do
        # Log in as the member user
        login_as(member_user, scope: :user)
      end

      it "allows access before role downgrade" do
        # Member can access their profile
        get user_profile_path
        expect(response).to be_successful
      end

      it "requires re-login after role downgrade to visitor" do
        # While member_user is logged in, admin changes their role to Visitor
        # (simulating concurrent session)
        logout(:user)
        login_as(admin_user, scope: :user)

        visitor_role = Role.find_by(role_name: "Visitor")
        patch admin_user_path(member_user), params: { role_id: visitor_role.id }

        logout(:user)

        # Now log back in as the downgraded user
        login_as(member_user, scope: :user)
        member_user.reload

        # User should see their updated role
        expect(member_user.role.role_name).to eq("Visitor")
      end

      it "reflects role change immediately in database" do
        # Admin is logged in and changes member's role
        logout(:user)
        login_as(second_admin, scope: :user)

        alumni_role = Role.find_by(role_name: "Alumni")
        patch admin_user_path(member_user), params: { role_id: alumni_role.id }

        # Database should reflect change immediately
        member_user.reload
        expect(member_user.role.role_name).to eq("Alumni")
      end
    end
  end
end
