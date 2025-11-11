# spec/features/event_check_in_spec.rb
require 'rails_helper'

RSpec.describe 'Event Check-in Feature', type: :feature do
  before do
    Role.find_or_create_by!(role_name: "Admin")
    Role.find_or_create_by!(role_name: "Alumni")
    Role.find_or_create_by!(role_name: "Member")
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

  it 'shows check-in button only for active events' do
    login_member!

    # Active event (currently happening)
    active_event = Event.create!(
      event_name: "Active Event",
      event_location: "MSC 101",
      event_info: "Currently active",
      event_type: "General meeting",
      event_start: 1.hour.ago,
      event_finish: 1.hour.from_now,
      speaker_name: "N/A",
      event_points: 5,
      is_public: true
    )

    # Future event (hasn't started)
    future_event = Event.create!(
      event_name: "Future Event",
      event_location: "MSC 102",
      event_info: "Not started yet",
      event_type: "General meeting",
      event_start: 1.day.from_now,
      event_finish: 2.days.from_now,
      speaker_name: "N/A",
      event_points: 5,
      is_public: true
    )

    visit events_path

    # Active event should show check-in button
    within("article.event-card", text: "Active Event") do
      expect(page).to have_button("Check In")
    end

    # Future event should NOT show check-in button
    within("article.event-card", text: "Future Event") do
      expect(page).not_to have_button("Check In")
    end
  end

  it 'does not show check-in button for past events' do
    login_member!

    past_event = Event.create!(
      event_name: "Past Event",
      event_location: "MSC 103",
      event_info: "Already finished",
      event_type: "General meeting",
      event_start: 2.days.ago,
      event_finish: 1.day.ago,
      speaker_name: "N/A",
      event_points: 5,
      is_public: true
    )

    visit events_path

    expect(page).to have_content("Past Event")
    expect(page).not_to have_button("Check In")
  end

  it 'does not show check-in button for social events (alumni)' do
    login_alumni!

    social_event = Event.create!(
      event_name: "Social Event",
      event_location: "MSC 105",
      event_info: "Social event currently active",
      event_type: "Social",
      event_start: 1.hour.ago,
      event_finish: 1.hour.from_now,
      speaker_name: "N/A",
      event_points: 5,
      is_public: true
    )

    visit events_path

    expect(page).not_to have_button("Check In")
  end

  it 'does not show check-in button for private events (alumni)' do
    login_alumni!

    private_event = Event.create!(
      event_name: "Private Event",
      event_location: "MSC 101",
      event_info: "Private event currently active",
      event_type: "General meeting",
      event_start: 1.hour.ago,
      event_finish: 1.hour.from_now,
      speaker_name: "N/A",
      event_points: 5,
      is_public: false
    )

    visit events_path

    expect(page).not_to have_button("Check In")
  end

  it 'allows member to check in to active public event' do
    login_member!

    event = Event.create!(
      event_name: "Public Meeting",
      event_location: "MSC 104",
      event_info: "Open to all",
      event_type: "General meeting",
      event_start: 1.hour.ago,
      event_finish: 1.hour.from_now,
      speaker_name: "N/A",
      event_points: 10,
      is_public: true
    )

    visit events_path

    within("article.event-card", text: "Public Meeting") do
      expect(page).to have_button("Check In")
      click_button "Check In"
      # Layout uses toast; assert visible state instead of flash text:
      expect(page).to have_content("✓ Checked In")
      expect(page).not_to have_button("Check In")
    end

    # DB invariant
    expect(Attendance.where(user: @member, event: event).count).to eq(1)
  end


  it 'prevents member from checking in twice to same event' do
    login_member!

    event = Event.create!(
      event_name: "Single Check-in Event",
      event_location: "MSC 106",
      event_info: "One check-in only",
      event_type: "General meeting",
      event_start: 1.hour.ago,
      event_finish: 1.hour.from_now,
      speaker_name: "N/A",
      event_points: 5,
      is_public: true
    )

    visit events_path
    within("article.event-card", text: "Single Check-in Event") do
      expect {
        click_button "Check In"
      }.to change { Attendance.where(user: @member, event: event).count }.by(1)

      expect(page).to have_content("✓ Checked In")
      expect(page).not_to have_button("Check In")
    end

    # Reload page and ensure the UI still blocks a second check-in
    visit events_path
    within("article.event-card", text: "Single Check-in Event") do
      expect(page).to have_content("✓ Checked In")
      expect(page).not_to have_button("Check In")
    end
    expect(Attendance.where(user: @member, event: event).count).to eq(1)
  end

  it 'allows member to check in to public event' do
    login_member!

    event = Event.create!(
      event_name: "Public Event",
      event_location: "MSC 108",
      event_info: "Public access",
      event_type: "General meeting",
      event_start: 1.hour.ago,
      event_finish: 1.hour.from_now,
      speaker_name: "N/A",
      event_points: 5,
      is_public: true
    )

    visit events_path
    within("article.event-card", text: "Public Event") do
      expect(page).to have_button("Check In")
    end
  end

  it 'allows member to check in to private event' do
    login_member!

    event = Event.create!(
      event_name: "Private Event",
      event_location: "MSC 109",
      event_info: "Members only",
      event_type: "General meeting",
      event_start: 1.hour.ago,
      event_finish: 1.hour.from_now,
      speaker_name: "N/A",
      event_points: 5,
      is_public: false
    )

    visit events_path
    within("article.event-card", text: "Private Event") do
      expect(page).to have_button("Check In")
    end
  end

  it 'allows alumni to check in to public event (excluding social event)' do
    login_alumni!

    event = Event.create!(
      event_name: "Public Event",
      event_location: "MSC 108",
      event_info: "Public access",
      event_type: "General meeting",
      event_start: 1.hour.ago,
      event_finish: 1.hour.from_now,
      speaker_name: "N/A",
      event_points: 5,
      is_public: true
    )

    social_event = Event.create!(
      event_name: "Social Event",
      event_location: "MSC 108",
      event_info: "Alumni cannot check in",
      event_type: "Social",
      event_start: 1.hour.ago,
      event_finish: 1.hour.from_now,
      speaker_name: "N/A",
      event_points: 5,
      is_public: true
    )

    visit events_path
    within("article.event-card", text: "Public Event") do
      expect(page).to have_button("Check In")
    end
    within("article.event-card", text: "Social Event") do
      expect(page).not_to have_button("Check In")
    end
  end

  it 'allows admin to check in to any event' do
    login_admin!

    public_event = Event.create!(
      event_name: "Public for Admin",
      event_location: "MSC 110",
      event_info: "Admin access public",
      event_type: "General meeting",
      event_start: 1.hour.ago,
      event_finish: 1.hour.from_now,
      speaker_name: "N/A",
      event_points: 5,
      is_public: true
    )

    private_event = Event.create!(
      event_name: "Private for Admin",
      event_location: "MSC 111",
      event_info: "Admin access private",
      event_type: "General meeting",
      event_start: 1.hour.ago,
      event_finish: 1.hour.from_now,
      speaker_name: "N/A",
      event_points: 5,
      is_public: false
    )

    visit events_path

    within("article.event-card", text: "Public for Admin") do
      expect(page).to have_button("Check In")
    end

    within("article.event-card", text: "Private for Admin") do
      expect(page).to have_button("Check In")
    end
  end

  it 'prevents duplicate attendances' do
    login_member!

    event = Event.create!(
      event_name: "Race Condition Test",
      event_location: "MSC 113",
      event_info: "Concurrent check-in test",
      event_type: "General meeting",
      event_start: 1.hour.ago,
      event_finish: 1.hour.from_now,
      speaker_name: "N/A",
      event_points: 5,
      is_public: true
    )

    # Simulate two simultaneous check-in attempts
    # First one succeeds
    attendance1 = Attendance.create(user: @member, event: event, checked_in_at: Time.current)
    expect(attendance1.persisted?).to be true

    # Second one fails due to unique index
    expect {
      Attendance.create!(user: @member, event: event, checked_in_at: Time.current)
    }.to raise_error(ActiveRecord::RecordInvalid)

    # Only one attendance record should exist
    expect(Attendance.where(user: @member, event: event).count).to eq(1)
  end


it 'ensures member can only check in once per event' do
  login_member!

  event = Event.create!(
    event_name: "Single Entry Event",
    event_location: "MSC 115",
    event_info: "One entry only",
    event_type: "General meeting",
    event_start: 1.hour.ago,
    event_finish: 1.hour.from_now,
    speaker_name: "N/A",
    event_points: 5,
    is_public: true
  )

  visit events_path
  within("article.event-card", text: "Single Entry Event") do
    expect {
      click_button "Check In"
    }.to change { Attendance.where(user: @member, event: event).count }.by(1)

    expect(page).to have_content("✓ Checked In")
    expect(page).not_to have_button("Check In")
  end

  # Still only one record after refresh, and button remains hidden
  visit events_path
  within("article.event-card", text: "Single Entry Event") do
    expect(page).to have_content("✓ Checked In")
    expect(page).not_to have_button("Check In")
  end
  expect(Attendance.where(user: @member, event: event).count).to eq(1)
end


# test for point incrementing when checking in

it 'increments user total_points correctly when checking in' do
  login_member!

  event = Event.create!(
    event_name: "Points Event",
    event_location: "MSC 101",
    event_info: "Earn points",
    event_type: "General meeting",
    event_start: 1.hour.ago,
    event_finish: 1.hour.from_now,
    speaker_name: "N/A",
    event_points: 10,
    is_public: true
  )

  expect(@member.total_points).to eq(0)

  visit events_path
  within("article.event-card", text: "Points Event") do
    click_button "Check In"
    expect(page).to have_content("✓ Checked In")
  end

  @member.reload
  expect(@member.total_points).to eq(10)
end
end
