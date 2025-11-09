# spec/features/events/help_spec.rb
require 'rails_helper'

RSpec.describe 'Help Page', type: :feature do
  before do
    Role.find_or_create_by!(role_name: "Admin")
    Role.find_or_create_by!(role_name: "Alumni")
    Role.find_or_create_by!(role_name: "Member")
    Role.find_or_create_by!(role_name: "Visitor")
  end

  def login_member!
    @member = User.create!(
      email: "member@example.com",
      first_name: "Test",
      last_name: "Member",
      uid: SecureRandom.uuid,
      avatar_url: "https://example.com/avatar.png",
      role: Role.find_by(role_name: "Member")
    )
    login_as(@member, scope: :user)
  end

  def login_visitor!
    @visitor = User.create!(
      email: "visitor@example.com",
      first_name: "Test",
      last_name: "Visitor",
      uid: SecureRandom.uuid,
      avatar_url: "https://example.com/avatar.png",
      role: Role.find_by(role_name: "Visitor")
    )
    login_as(@visitor, scope: :user)
  end

  def login_alumni!
    @alumni = User.create!(
      email: "alumni@example.com",
      first_name: "Test",
      last_name: "Alumni",
      uid: SecureRandom.uuid,
      avatar_url: "https://example.com/avatar.png",
      role: Role.find_by(role_name: "Alumni")
    )
    login_as(@alumni, scope: :user)
  end

  def login_admin!
    @admin = User.create!(
      email: "admin@example.com",
      first_name: "Test",
      last_name: "Admin",
      uid: SecureRandom.uuid,
      avatar_url: "https://example.com/admin.png",
      role: Role.find_by(role_name: "Admin")
    )
    login_as(@admin, scope: :user)
  end

  # 1. Visitor Role Tests
  it 'displays general help content for visitors' do
    login_visitor!
    visit help_path

    expect(page).to have_content("Managing Events")
    expect(page).to have_content("Your Profile")
    expect(page).to have_content("Using Chatrooms")
    expect(page).to have_content("General Tips")
  end

  it 'does not show admin sections to visitors' do
    login_visitor!
    visit help_path

    expect(page).not_to have_css("#admin-section")
    expect(page).not_to have_css(".help-card-admin")
    expect(page).not_to have_css(".admin-badge")
  end

  it 'does not show alumni warnings to visitors' do
    login_visitor!
    visit help_path

    expect(page).not_to have_content("Alumni Note:")
    expect(page).not_to have_content("You cannot check in to Social Events")
  end

  it 'displays check-in instructions for visitors' do
    login_visitor!
    visit help_path

    within("#events-section") do
      expect(page).to have_content("Earn points by checking in to events you attend")
      expect(page).to have_content("You can only check in during the event's active time period")
    end
  end

  # 2. Member Role Tests
  it 'displays general help content for members' do
    login_member!
    visit help_path

    expect(page).to have_content("Managing Events")
    expect(page).to have_content("Your Profile")
    expect(page).to have_content("Using Chatrooms")
    expect(page).to have_content("General Tips")
  end

  it 'does not show admin sections to members' do
    login_member!
    visit help_path

    expect(page).not_to have_css("#admin-section")
    expect(page).not_to have_css(".help-card-admin")
    expect(page).not_to have_css(".admin-badge")
  end

  it 'does not show alumni warnings to members' do
    login_member!
    visit help_path

    expect(page).not_to have_content("Alumni Note:")
    expect(page).not_to have_content("You cannot check in to Social Events")
  end

  it 'displays check-in instructions for members' do
    login_member!
    visit help_path

    within("#events-section") do
      expect(page).to have_content("Earn points by checking in to events you attend")
      expect(page).to have_content("You can only check in during the event's active time period")
    end
  end

  # 3. Alumni Role Tests
  it 'displays general help content for alumni' do
    login_alumni!
    visit help_path

    expect(page).to have_content("Managing Events")
    expect(page).to have_content("Your Profile")
    expect(page).to have_content("Using Chatrooms")
    expect(page).to have_content("General Tips")
  end

  it 'displays alumni-specific warning about Social Events' do
    login_alumni!
    visit help_path

    expect(page).to have_css(".help-warning")
    expect(page).to have_content("Alumni Note:")
    expect(page).to have_content("You cannot check in to Social Events, but you can attend all other event types")
  end

  it 'does not show admin sections to alumni' do
    login_alumni!
    visit help_path

    expect(page).not_to have_css("#admin-section")
    expect(page).not_to have_css(".help-card-admin")
    expect(page).not_to have_css(".admin-badge")
  end

  # 4. Admin Role Tests
  it 'displays all general content for admins' do
    login_admin!
    visit help_path

    expect(page).to have_content("Managing Events")
    expect(page).to have_content("Your Profile")
    expect(page).to have_content("Using Chatrooms")
    expect(page).to have_content("General Tips")
  end

  it 'displays admin sections for admins' do
    login_admin!
    visit help_path

    expect(page).to have_css("#admin-section")
    expect(page).to have_content("Admin Tools")
  end

  it 'displays admin cards with visual distinction' do
    login_admin!
    visit help_path

    expect(page).to have_css(".help-card-admin")
    expect(page).to have_css(".admin-badge")
  end

  it 'displays event management documentation for admins' do
    login_admin!
    visit help_path

    within("#admin-section") do
      expect(page).to have_content("Creating & Managing Events")
      expect(page).to have_content("Creating a New Event:")
      expect(page).to have_content('Click the "➕ Create New Event" button')
      expect(page).to have_content("Fill in all required fields")
    end
  end

  it 'displays user management documentation for admins' do
    login_admin!
    visit help_path

    within("#admin-section") do
      expect(page).to have_content("Managing Users")
      expect(page).to have_content("Administer user accounts and permissions")
      expect(page).to have_content('Click on "👥 Manage Users" in the sidebar')
      expect(page).to have_content("Change user roles (Member, Alumni, Admin, Visitor)")
    end
  end

  it 'displays role permissions explanation for admins' do
    login_admin!
    visit help_path

    within("#admin-section") do
      expect(page).to have_content("Admin: Full access to all features")
      expect(page).to have_content("Member: Can check in to all events")
      expect(page).to have_content("Alumni: Can check in to all events except Social Events")
      expect(page).to have_content("Visitor: Can only view public events, cannot check in")
    end
  end
end
