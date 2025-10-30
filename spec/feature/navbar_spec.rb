# spec/features/navbar_spec.rb
require 'rails_helper'

RSpec.describe 'Navbar Navigation', type: :feature do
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

  it 'shows all navigation buttons' do
    login_admin!

    visit events_path

    within('.sidebar') do
    expect(page).to have_content('Events')
    expect(page).to have_content('Chatrooms')
    expect(page).to have_content('Profile')
    expect(page).to have_content('Sign Out')
    end
  end

  it 'navigates to events index page when clicked' do
    login_admin!

    visit root_path

    within('.sidebar') do
    click_link 'Events'
    end

    expect(current_path).to eq(events_path)
    expect(page).to have_content('Current Events')
    expect(page).to have_content('Past Events')
  end
end
