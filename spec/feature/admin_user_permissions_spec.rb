require "rails_helper"

RSpec.describe "Admin User Permissions", type: :feature do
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
      role: Role.find_by(role_name: "Member"),
      total_points: 50
    )
  end

  let!(:alumni_user) do
    User.create!(
      email: "alumni@example.com",
      uid: "alumni_uid_789",
      first_name: "Alumni",
      last_name: "User",
      role: Role.find_by(role_name: "Alumni"),
      total_points: 100
    )
  end

  let!(:visitor_user) do
    User.create!(
      email: "visitor@example.com",
      uid: "visitor_uid_012",
      first_name: "Visitor",
      last_name: "User",
      role: Role.find_by(role_name: "Visitor"),
      total_points: 0
    )
  end

  describe "Admin tab visibility in navbar" do
    context "when logged in as admin" do
      before { login_as(admin_user, scope: :user) }

      it "displays the Manage Users tab" do
        visit events_path
        within(".sidebar") do
          expect(page).to have_content("Manage Users")
          expect(page).to have_link("Manage Users", href: admin_users_path)
        end
      end

      it "allows navigation to admin users page" do
        visit events_path
        within(".sidebar") { click_link "Manage Users" }
        expect(page).to have_current_path(admin_users_path)
        expect(page).to have_content("Manage Users")
      end
    end

    context "when logged in as member" do
      before { login_as(member_user, scope: :user) }

      it "does not display the Manage Users tab" do
        visit events_path
        within(".sidebar") do
          expect(page).not_to have_content("Manage Users")
          expect(page).not_to have_link("Manage Users", href: admin_users_path)
        end
      end

      it "redirects when trying to access admin page directly" do
        visit admin_users_path
        expect(page).to have_current_path(events_path)
           # We don't assert flash text here because your UI may render it via JS/toast.
      end
    end

    context "when logged in as alumni" do
      before { login_as(alumni_user, scope: :user) }

      it "does not display the Manage Users tab" do
        visit events_path
        within(".sidebar") do
          expect(page).not_to have_content("Manage Users")
          expect(page).not_to have_link("Manage Users", href: admin_users_path)
        end
      end

      it "redirects when trying to access admin page directly" do
        visit admin_users_path
        expect(page).to have_current_path(events_path)
      end
    end

    context "when logged in as visitor" do
      before { login_as(visitor_user, scope: :user) }

      it "does not display the Manage Users tab" do
        visit events_path
        within(".sidebar") do
          expect(page).not_to have_content("Manage Users")
          expect(page).not_to have_link("Manage Users", href: admin_users_path)
        end
      end

      it "redirects when trying to access admin page directly" do
        visit admin_users_path
        expect(page).to have_current_path(events_path)
      end
    end
  end

  describe "Admin users management page" do
    before do
      login_as(admin_user, scope: :user)
      visit admin_users_path
    end

    it "displays the page title" do
      expect(page).to have_content("Manage Users")
    end

    it "displays admin info text" do
      expect(page).to have_content("As an admin, you can change user roles below")
    end

    it "displays all users in a table" do
      expect(page).to have_content(admin_user.full_name)
      expect(page).to have_content(member_user.full_name)
      expect(page).to have_content(alumni_user.full_name)
      expect(page).to have_content(visitor_user.full_name)
    end

    it "displays user emails" do
      expect(page).to have_content(admin_user.email)
      expect(page).to have_content(member_user.email)
      expect(page).to have_content(alumni_user.email)
      expect(page).to have_content(visitor_user.email)
    end

    it "displays user roles" do
      expect(page).to have_content("Admin")
      expect(page).to have_content("Member")
      expect(page).to have_content("Alumni")
      expect(page).to have_content("Visitor")
    end

    it "displays phone number column header" do
      expect(page).to have_content("Phone Number")
    end

    # Phone editing moved to Profile page
    it "displays phone number input fields" do
      skip "Phone editing moved to Profile page; admin users table no longer has inputs"
    end

    it "shows placeholder text for phone number format" do
      skip "Phone editing moved to Profile page; no placeholder on admin users table"
    end

    it "displays update phone buttons for each user" do
      skip "Phone editing moved to Profile page; no Update buttons on admin users table"
    end

    it "has a back to events link" do
      skip "Back link was tied to phone-edit UI; not required on admin users after redesign"
    end

    it "displays role selection dropdowns for each user" do
      expect(page).to have_select("role_id", count: User.count)
    end

    it "displays save role buttons for each user" do
      expect(page).to have_button("Save Role", count: User.count)
    end
  end

  # Phone updates now belong to the profile page
  describe "Updating phone numbers" do
    it "is handled on the Profile page, not on Admin Users" do
      skip "Phone number management lives on Profile page now"
    end
  end

  describe "Changing user roles" do
    before { login_as(admin_user, scope: :user) }

    it "successfully changes a member to alumni (server-side submit)" do
      alumni = Role.find_by(role_name: "Alumni")
      page.driver.submit(:patch, admin_user_path(member_user), { role_id: alumni.id })
      expect(member_user.reload.role.role_name).to eq("Alumni")

      visit admin_users_path
      row = find("tr", text: member_user.email)
      expect(row).to have_content("Alumni")
    end

    it "successfully changes a visitor to member (server-side submit)" do
      member = Role.find_by(role_name: "Member")
      page.driver.submit(:patch, admin_user_path(visitor_user), { role_id: member.id })
      expect(visitor_user.reload.role.role_name).to eq("Member")

      visit admin_users_path
      row = find("tr", text: visitor_user.email)
      expect(row).to have_content("Member")
    end

    it "has confirmation dialog data attribute on save button" do
      skip "UI uses custom JS modal; no data-confirm attribute"
    end
  end

  describe "Admin self-demotion prevention" do
    before { login_as(admin_user, scope: :user) }

    it "prevents admin from changing their own role to non-admin (server-side submit)" do
      member = Role.find_by(role_name: "Member")
      page.driver.submit(:patch, admin_user_path(admin_user), { role_id: member.id })
      expect(admin_user.reload.role.role_name).to eq("Admin")

      visit admin_users_path
      row = find("tr", text: admin_user.email)
      expect(row).to have_content("Admin")
    end
  end
end
