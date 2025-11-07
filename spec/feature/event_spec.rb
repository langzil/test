# spec/features/events/create_event_spec.rb
require 'rails_helper'

RSpec.describe 'Viewing all Events', type: :feature do
  before do
    Role.find_or_create_by!(role_name: "Admin")
    Role.find_or_create_by!(role_name: "Member")
  end

  def login_admin!
    user = User.create!(
      email: "admin@example.com",
      first_name: "Test Admin",
      last_name: "User",
      uid: SecureRandom.uuid,
      avatar_url: "https://example.com/a.png",
      role: Role.find_by(role_name: "Admin")
    )
    login_as(user, scope: :user)
  end

  it 'valid on index page' do
    login_admin!

    # Create event
    event = Event.create!(
      event_name: "Test Event",
      event_location: "MSC 123",
      event_info: "Discussing something.",
      event_type: "Speaker Event",
      event_start: Time.zone.parse('2026-10-11 09:00:00'),
      event_finish: Time.zone.parse('2026-10-11 17:00:00'),
      speaker_name: "Dr. Test",
      event_points: 2,
      is_public: true
    )

    visit events_path

    # Verify the page loads and shows expected data
    expect(page).to have_content("Test Event")
    expect(page).to have_content("MSC 123")
    expect(page).to have_content("Discussing something.")
    expect(page).to have_content("Speaker Event")
    expect(page).to have_content("Dr. Test")
    expect(page).to have_content("October 11, 2026 4:00 AM")
    expect(page).to have_content("October 11, 2026 12:00 PM")
  end

  it 'does not show invalid or private events on index page' do
    login_admin!

    # Create invalid event (missing required fields or invalid speaker for type)
    invalid_event = Event.create(
      event_name: "",
      event_location: "MSC 123",
      event_info: "Discussing something.",
      event_type: "Speaker Event",
      event_start: Time.zone.parse('2026-10-11 09:00:00'),
      event_finish: Time.zone.parse('2026-10-11 08:00:00'),
      speaker_name: nil,
      event_points: -1,
      is_public: true
    )

    visit events_path

    # Verify that invalid event is NOT shown
    expect(page).not_to have_content("MSC 123")
    expect(page).not_to have_content("Discussing something.")
    expect(page).not_to have_content("Speaker Event")
  end
end

RSpec.describe 'Creating an Event', type: :feature do
  before do
    Role.find_or_create_by!(role_name: "Admin")
    Role.find_or_create_by!(role_name: "Member")
  end

  def login_admin!
    user = User.create!(
      email: "admin@example.com",
      first_name: "Test Admin",
      last_name: "User",
      uid: SecureRandom.uuid,
      avatar_url: "https://example.com/a.png",
      role: Role.find_by(role_name: "Admin")
    )
    login_as(user, scope: :user)
  end

  it 'with valid inputs' do
    login_admin!
    visit new_event_path

    fill_in  'event_name',     with: 'YAF Kickoff'
    select   Event::EVENT_TYPES.first, from: 'event_type'
    fill_in  'event_location',  with: 'MSC 2406'
    fill_in  'event_info',      with: 'Meet the officers, free snacks!'

    # datetime-local expects "YYYY-MM-DDTHH:MM"
    find('#event_start').set('2025-10-05T18:00')
    find('#event_finish').set('2025-10-05T19:30')

    fill_in  'speaker_name',          with: 'Dr. Rivera'
    fill_in  'event_points',          with: 10
    check    'event_is_public'
    click_button 'Create Event'

    expect(page).to have_content('YAF Kickoff')
    expect(page).to have_content('MSC 2406')
    expect(page).to have_content('Meet the officers, free snacks!')
    expect(page).to have_content('10')
  end

  it 'shows validation errors for missing required fields' do
    login_admin!
    visit new_event_path
    click_button 'Create Event'
    expect(page).to have_css('#error_explanation')
    expect(page).to have_content('prohibited this event from being saved')
  end
end

# testing event update
RSpec.describe 'Updating an Event', type: :feature do
  before do
    Role.find_or_create_by!(role_name: "Admin")
    Role.find_or_create_by!(role_name: "Member")
  end

  def login_admin!
    user = User.create!(
      email: "admin@example.com",
      first_name: "Test Admin",
      last_name: "User",
      uid: SecureRandom.uuid,
      avatar_url: "https://example.com/a.png",
      role: Role.find_by(role_name: "Admin")
    )
    login_as(user, scope: :user)
  end

  it 'with valid inputs' do
    login_admin!

    event = Event.create!(
      event_name: "Initial Event",
      event_location: "MSC 100",
      event_info: "Initial info.",
      event_type: "Speaker Event",
      event_start: Time.zone.parse('2026-10-11 09:00:00'),
      event_finish: Time.zone.parse('2026-10-11 17:00:00'),
      speaker_name: "Dr. Initial",
      event_points: 5,
      is_public: true
    )

    visit edit_event_path(event)

    fill_in  'event_name',     with: 'Updated Event'
    fill_in  'event_location',  with: 'MSC 200'
    fill_in  'event_info',      with: 'Updated info.'
    fill_in  'speaker_name',    with: 'Dr. Updated'
    fill_in  'event_points',    with: 15
    click_button 'Update Event'

    expect(page).to have_content('Updated Event')
    expect(page).to have_content('MSC 200')
    expect(page).to have_content('Updated info.')
    expect(page).to have_content('15')
  end

  it 'valid error for bad inputs' do
    login_admin!

    event = Event.create!(
      event_name: "Initial Event",
      event_location: "MSC 100",
      event_info: "Initial info.",
      event_type: "Speaker Event",
      event_start: Time.zone.parse('2026-10-11 09:00:00'),
      event_finish: Time.zone.parse('2026-10-11 17:00:00'),
      speaker_name: "Dr. Initial",
      event_points: 5,
      is_public: true
    )

    visit edit_event_path(event)

    fill_in  'event_name',     with: ''
    fill_in  'event_location',  with: ''
    fill_in  'event_info',      with: ''
    fill_in  'speaker_name',    with: ''
    fill_in  'event_points',    with: -10
    click_button 'Update Event'

    expect(page).to have_css('#error_explanation')
    expect(page).to have_content('prohibited this event from being saved')
  end
end

RSpec.describe 'Current and Past Events Display', type: :feature do
  before do
    Role.find_or_create_by!(role_name: "Admin")
    Role.find_or_create_by!(role_name: "Member")
  end

  def login_admin!
    user = User.create!(
      email: "admin@example.com",
      first_name: "Test Admin",
      last_name: "User",
      uid: SecureRandom.uuid,
      avatar_url: "https://example.com/a.png",
      role: Role.find_by(role_name: "Admin")
    )
    login_as(user, scope: :user)
  end

  # Sunny Day Tests

  it 'current events display correctly' do
    login_admin!

    current_event = Event.create!(
      event_name: "Upcoming Workshop",
      event_location: "MSC 101",
      event_info: "Learn Ruby on Rails",
      event_type: "Speaker Event",
      event_start: 1.day.from_now,
      event_finish: 2.days.from_now,
      speaker_name: "John Doe",
      event_points: 5,
      is_public: true
    )

    visit events_path

    expect(page).to have_content("Current Events")
    expect(page).to have_content("Upcoming Workshop")
    expect(page).to have_content("MSC 101")
    expect(page).to have_content("Learn Ruby on Rails")
    expect(page).to have_content("John Doe")
  end

  it 'past events display correctly' do
    login_admin!

    past_event = Event.create!(
      event_name: "Old Meeting",
      event_location: "MSC 202",
      event_info: "Quarterly review",
      event_type: "Speaker Event",
      event_start: 5.days.ago,
      event_finish: 4.days.ago,
      speaker_name: "Bob Jones",
      event_points: 5,
      is_public: true
    )

    visit events_path

    expect(page).to have_content("Past Events")
    expect(page).to have_content("Old Meeting")
    expect(page).to have_content("MSC 202")
    expect(page).to have_content("Quarterly review")
    expect(page).to have_content("Bob Jones")
  end

  # Rainy Day Tests

  it 'shows message when no current events exist' do
    login_admin!

    Event.create!(
      event_name: "Past Event Only",
      event_location: "MSC 100",
      event_info: "Already done",
      event_type: "Speaker Event",
      event_start: 2.days.ago,
      event_finish: 1.day.ago,
      speaker_name: "Speaker",
      event_points: 5,
      is_public: true
    )

    visit events_path

    expect(page).to have_content("Current Events")
    expect(page).to have_content("No current events at this time.")
    expect(page).not_to have_css("h2:contains('Current Events') + table")
  end

  it 'shows message when no past events exist' do
    login_admin!

    Event.create!(
      event_name: "Current Event Only",
      event_location: "MSC 100",
      event_info: "Coming up",
      event_type: "Speaker Event",
      event_start: 1.day.from_now,
      event_finish: 2.days.from_now,
      speaker_name: "Speaker",
      event_points: 5,
      is_public: true
    )

    visit events_path

    expect(page).to have_content("Past Events")
    expect(page).to have_content("No past events.")
    expect(page).not_to have_css("h2:contains('Past Events') + table")
  end
end
