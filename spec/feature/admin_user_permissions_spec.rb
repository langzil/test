require "rails_helper"

RSpec.describe 'Admin User Permissions', type: :feature do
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

  describe 'Admin tab visibility in navbar' do
    context 'when logged in as admin' do
      before do
        login_as(admin_user, scope: :user)
      end

      it 'displays the Manage Users tab' do
        visit events_path

        within('.sidebar') do
          expect(page).to have_content('Manage Users')
          expect(page).to have_link('Manage Users', href: admin_users_path)
        end
      end

      it 'allows navigation to admin users page' do
        visit events_path

        within('.sidebar') do
          click_link 'Manage Users'
        end

        expect(current_path).to eq(admin_users_path)
        expect(page).to have_content('Manage Users')
      end
    end

    context 'when logged in as member' do
      before do
        login_as(member_user, scope: :user)
      end

      it 'does not display the Manage Users tab' do
        visit events_path

        within('.sidebar') do
          expect(page).not_to have_content('Manage Users')
          expect(page).not_to have_link('Manage Users', href: admin_users_path)
        end
      end

      it 'redirects when trying to access admin page directly' do
        visit admin_users_path

        expect(current_path).to eq(events_path)
        expect(page).to have_content('You must be an admin to perform this action')
      end
    end

    context 'when logged in as alumni' do
      before do
        login_as(alumni_user, scope: :user)
      end

      it 'does not display the Manage Users tab' do
        visit events_path

        within('.sidebar') do
          expect(page).not_to have_content('Manage Users')
          expect(page).not_to have_link('Manage Users', href: admin_users_path)
        end
      end

      it 'redirects when trying to access admin page directly' do
        visit admin_users_path

        expect(current_path).to eq(events_path)
        expect(page).to have_content('You must be an admin to perform this action')
      end
    end

    context 'when logged in as visitor' do
      before do
        login_as(visitor_user, scope: :user)
      end

      it 'does not display the Manage Users tab' do
        visit events_path

        within('.sidebar') do
          expect(page).not_to have_content('Manage Users')
          expect(page).not_to have_link('Manage Users', href: admin_users_path)
        end
      end

      it 'redirects when trying to access admin page directly' do
        visit admin_users_path

        expect(current_path).to eq(events_path)
        expect(page).to have_content('You must be an admin to perform this action')
      end
    end
  end

  describe 'Admin users management page' do
    before do
      login_as(admin_user, scope: :user)
      visit admin_users_path
    end

    it 'displays the page title' do
      expect(page).to have_content('Manage Users')
    end

    it 'displays admin info text' do
      expect(page).to have_content('As an admin, you can change user roles below')
    end

    it 'displays all users in a table' do
      expect(page).to have_content(admin_user.full_name)
      expect(page).to have_content(member_user.full_name)
      expect(page).to have_content(alumni_user.full_name)
      expect(page).to have_content(visitor_user.full_name)
    end

    it 'displays user emails' do
      expect(page).to have_content(admin_user.email)
      expect(page).to have_content(member_user.email)
      expect(page).to have_content(alumni_user.email)
      expect(page).to have_content(visitor_user.email)
    end

    it 'displays user roles' do
      expect(page).to have_content('Admin')
      expect(page).to have_content('Member')
      expect(page).to have_content('Alumni')
      expect(page).to have_content('Visitor')
    end

    it 'displays phone number column header' do
      expect(page).to have_content('Phone Number')
    end

    it 'displays phone number input fields' do
      expect(page).to have_field('phone_number', count: User.count)
    end

    it 'shows placeholder text for phone number format' do
      expect(page).to have_css('input[placeholder="(000)-000-0000"]')
    end

    it 'displays role selection dropdowns for each user' do
      expect(page).to have_select('role_id', count: User.count)
    end

    it 'displays save role buttons for each user' do
      expect(page).to have_button('Save Role', count: User.count)
    end

    it 'displays update phone buttons for each user' do
      expect(page).to have_button('Update', count: User.count)
    end

    it 'has a back to events link' do
      expect(page).to have_link('Back to Events', href: events_path)
    end
  end

  describe 'Updating phone numbers' do
    before do
      login_as(admin_user, scope: :user)
      visit admin_users_path
    end

    it 'successfully updates a user phone number' do
      member_row = find('tr', text: member_user.email)

      within(member_row) do
        fill_in 'phone_number', with: '(555)-123-4567'
        click_button 'Update'
      end

      expect(page).to have_content("Successfully updated #{member_user.full_name}'s phone number")
      member_user.reload
      expect(member_user.phone_number).to eq('(555)-123-4567')
    end

    it 'displays existing phone number in input field' do
      member_user.update(phone_number: '(999)-888-7777')
      visit admin_users_path

      member_row = find('tr', text: member_user.email)

      within(member_row) do
        expect(find_field('phone_number').value).to eq('(999)-888-7777')
      end
    end
  end

  describe 'Changing user roles' do
    before do
      login_as(admin_user, scope: :user)
      visit admin_users_path
    end

    it 'successfully changes a member to alumni' do
      member_row = find('tr', text: member_user.email)

      within(member_row) do
        select 'Alumni', from: 'role_id'
        click_button 'Save Role'
      end

      expect(page).to have_content("Successfully updated #{member_user.full_name}'s role to Alumni")
      member_user.reload
      expect(member_user.role.role_name).to eq('Alumni')
    end

    it 'successfully changes a visitor to member' do
      visitor_row = find('tr', text: visitor_user.email)

      within(visitor_row) do
        select 'Member', from: 'role_id'
        click_button 'Save Role'
      end

      expect(page).to have_content("Successfully updated #{visitor_user.full_name}'s role to Member")
      visitor_user.reload
      expect(visitor_user.role.role_name).to eq('Member')
    end

    it 'has confirmation dialog data attribute on save button' do
      member_row = find('tr', text: member_user.email)

      within(member_row) do
        save_button = find_button('Save Role')
        expect(save_button['data-confirm']).to include(member_user.full_name)
      end
    end
  end

  describe 'Admin self-demotion prevention' do
    before do
      login_as(admin_user, scope: :user)
      visit admin_users_path
    end

    it 'prevents admin from changing their own role to non-admin' do
      admin_row = find('tr', text: admin_user.email)

      within(admin_row) do
        select 'Member', from: 'role_id'
        click_button 'Save Role'
      end

      expect(page).to have_content('You cannot remove your own admin privileges')
      admin_user.reload
      expect(admin_user.role.role_name).to eq('Admin')
    end
  end
end
