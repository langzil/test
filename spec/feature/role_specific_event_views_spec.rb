require 'rails_helper'

RSpec.describe 'Role-Specific Event Views', type: :feature do
  # Setup roles before each test
  before do
    Role.find_or_create_by!(role_name: "Admin")
    Role.find_or_create_by!(role_name: "Member")
    Role.find_or_create_by!(role_name: "Alumni")
    Role.find_or_create_by!(role_name: "Visitor")
  end

  # Helper method to create a user with a specific role
  def create_user_with_role(role_name)
    User.create!(
      email: "#{role_name.downcase}@example.com",
      first_name: "Test",
      last_name: role_name,
      uid: SecureRandom.uuid,
      avatar_url: "https://example.com/avatar.png",
      role: Role.find_by(role_name: role_name)
    )
  end

  # Create test events (1 public, 1 private)
  let!(:public_event) do
    Event.create!(
      event_name: "Public Event",
      event_location: "MSC 101",
      event_info: "Open to everyone",
      event_type: "Social",
      event_start: 1.day.from_now,
      event_finish: 2.days.from_now,
      event_points: 10,
      is_public: true
    )
  end

  let!(:private_event) do
    Event.create!(
      event_name: "Private Event",
      event_location: "MSC 202",
      event_info: "Members only",
      event_type: "General meeting",
      event_start: 3.days.from_now,
      event_finish: 4.days.from_now,
      event_points: 15,
      is_public: false
    )
  end

  # ADMIN TESTS
  describe 'Admin user' do
    it 'can see both public and private events' do
      admin = create_user_with_role("Admin")
      login_as(admin, scope: :user)

      visit events_path

      # Should see both events
      expect(page).to have_content("Public Event")
      expect(page).to have_content("Private Event")
      expect(page).to have_content("Open to everyone")
      expect(page).to have_content("Members only")
    end

    it 'can see Edit and Delete buttons for events' do
      admin = create_user_with_role("Admin")
      login_as(admin, scope: :user)

      visit events_path

      # Should see admin controls
      expect(page).to have_link("Edit", count: 2)  # One for each event
      expect(page).to have_link("Delete", count: 2)
    end

    it 'can see New Event button' do
      admin = create_user_with_role("Admin")
      login_as(admin, scope: :user)

      visit events_path

      expect(page).to have_link("New Event")
    end
  end

  # MEMBER TESTS
  describe 'Member user' do
    it 'can see both public and private events' do
      member = create_user_with_role("Member")
      login_as(member, scope: :user)

      visit events_path

      # Should see both events
      expect(page).to have_content("Public Event")
      expect(page).to have_content("Private Event")
      expect(page).to have_content("Open to everyone")
      expect(page).to have_content("Members only")
    end

    it 'cannot see Edit and Delete buttons' do
      member = create_user_with_role("Member")
      login_as(member, scope: :user)

      visit events_path

      # Should NOT see admin controls
      expect(page).not_to have_link("Edit")
      expect(page).not_to have_link("Delete")
    end

    it 'cannot see New Event button' do
      member = create_user_with_role("Member")
      login_as(member, scope: :user)

      visit events_path

      expect(page).not_to have_link("New Event")
    end
  end

  # ALUMNI TESTS
  describe 'Alumni user' do
    it 'can see both public and private events' do
      alumni = create_user_with_role("Alumni")
      login_as(alumni, scope: :user)

      visit events_path

      # Should see both events
      expect(page).to have_content("Public Event")
      expect(page).to have_content("Private Event")
      expect(page).to have_content("Open to everyone")
      expect(page).to have_content("Members only")
    end

    it 'cannot see Edit and Delete buttons' do
      alumni = create_user_with_role("Alumni")
      login_as(alumni, scope: :user)

      visit events_path

      # Should NOT see admin controls
      expect(page).not_to have_link("Edit")
      expect(page).not_to have_link("Delete")
    end

    it 'cannot see New Event button' do
      alumni = create_user_with_role("Alumni")
      login_as(alumni, scope: :user)

      visit events_path

      expect(page).not_to have_link("New Event")
    end
  end

  # VISITOR TESTS
  describe 'Visitor user' do
    it 'can only see public events' do
      visitor = create_user_with_role("Visitor")
      login_as(visitor, scope: :user)

      visit events_path

      # Should see only public event
      expect(page).to have_content("Public Event")
      expect(page).to have_content("Open to everyone")

      # Should NOT see private event
      expect(page).not_to have_content("Private Event")
      expect(page).not_to have_content("Members only")
    end

    it 'cannot see Edit and Delete buttons' do
      visitor = create_user_with_role("Visitor")
      login_as(visitor, scope: :user)

      visit events_path

      # Should NOT see admin controls
      expect(page).not_to have_link("Edit")
      expect(page).not_to have_link("Delete")
    end

    it 'cannot see New Event button' do
      visitor = create_user_with_role("Visitor")
      login_as(visitor, scope: :user)

      visit events_path

      expect(page).not_to have_link("New Event")
    end
  end

  # UNAUTHENTICATED USER TESTS
  describe 'Unauthenticated user (not logged in)' do
    it 'can only see public events' do
      visit events_path

      # Should see only public event
      expect(page).to have_content("Public Event")
      expect(page).to have_content("Open to everyone")

      # Should NOT see private event
      expect(page).not_to have_content("Private Event")
      expect(page).not_to have_content("Members only")
    end

    it 'cannot see Edit and Delete buttons' do
      visit events_path

      # Should NOT see admin controls
      expect(page).not_to have_link("Edit")
      expect(page).not_to have_link("Delete")
    end

    it 'cannot see New Event button' do
      visit events_path

      expect(page).not_to have_link("New Event")
    end
  end

  # EDGE CASES
  describe 'Edge cases' do
    it 'shows correct message when no public events exist for visitors' do
      # Delete the public event, keep only private
      public_event.destroy!

      visitor = create_user_with_role("Visitor")
      login_as(visitor, scope: :user)

      visit events_path

      expect(page).to have_content("No current events at this time.")
      expect(page).not_to have_content("Private Event")
    end

    it 'admin sees all events even when only private events exist' do
      # Delete the public event, keep only private
      public_event.destroy!

      admin = create_user_with_role("Admin")
      login_as(admin, scope: :user)

      visit events_path

      expect(page).to have_content("Private Event")
      expect(page).not_to have_content("No current events at this time.")
    end

    it 'member sees all events even when only private events exist' do
      # Delete the public event, keep only private
      public_event.destroy!

      member = create_user_with_role("Member")
      login_as(member, scope: :user)

      visit events_path

      expect(page).to have_content("Private Event")
      expect(page).not_to have_content("No current events at this time.")
    end
  end
end
