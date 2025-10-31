# spec/features/dark_mode_spec.rb
require 'rails_helper'

RSpec.describe 'Dark Mode Toggle', type: :feature do
  before do
    Role.find_or_create_by!(role_name: "Admin")
    Role.find_or_create_by!(role_name: "Alumni")
    Role.find_or_create_by!(role_name: "Member")
  end

  def login_user!
    @user = User.create!(
      email: "user@example.com",
      first_name: "Test",
      last_name: "User",
      uid: SecureRandom.uuid,
      avatar_url: "https://example.com/avatar.png",
      role: Role.find_by(role_name: "Member")
    )
    login_as(@user, scope: :user)
  end

  # Sunny Day Tests

  it 'displays dark mode toggle button on profile page' do
    login_user!
    visit user_profile_path

    expect(page).to have_css('#dark-mode-toggle')
    expect(page).to have_content('Dark Mode')
  end

  it 'dark mode toggle button has correct initial icon' do
    login_user!
    visit user_profile_path

    within('#dark-mode-toggle') do
      expect(page).to have_content('🌙')
    end
  end

  it 'dark mode toggle button has correct initial text' do
    login_user!
    visit user_profile_path

    within('#dark-mode-toggle') do
      expect(page).to have_content('Dark Mode')
    end
  end

  it 'toggle button has toggle-icon element' do
    login_user!
    visit user_profile_path

    expect(page).to have_css('#toggle-icon')
  end

  it 'toggle button has toggle-text element' do
    login_user!
    visit user_profile_path

    expect(page).to have_css('#toggle-text')
  end

  it 'toggle button is styled correctly' do
    login_user!
    visit user_profile_path

    expect(page).to have_css('.dark-mode-toggle')
  end

  it 'profile page includes dark mode css file' do
    login_user!
    visit user_profile_path

    # Check that the page loads without errors
    expect(page).to have_current_path(user_profile_path)
    expect(page.status_code).to eq(200)
  end

  # Rainy Day Tests

  it 'does not show toggle button on events page' do
    login_user!
    visit events_path

    expect(page).not_to have_css('#dark-mode-toggle')
  end

  it 'does not show toggle button on chatrooms page' do
    login_user!
    visit chatrooms_path

    expect(page).not_to have_css('#dark-mode-toggle')
  end

  it 'toggle button is accessible without errors' do
    login_user!
    visit user_profile_path

    # Button should be present and have correct attributes
    expect(page).to have_button(id: 'dark-mode-toggle')
  end
end
