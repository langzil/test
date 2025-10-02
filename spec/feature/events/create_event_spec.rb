# spec/features/events/create_event_spec.rb
require 'rails_helper'

RSpec.describe 'Creating an Event', type: :feature do
  def login_admin!
    admin = Admin.create!(
      email: "admin@example.com",
      full_name: "Test Admin",
      uid: SecureRandom.uuid,
      avatar_url: "https://example.com/a.png"
    )
    login_as(admin, scope: :admin)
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
