# spec/feature/chatroom_access_spec.rb
require 'rails_helper'

RSpec.feature "Chatroom Access Control", type: :feature do
  let(:admin_role) { Role.create!(role_name: "Admin") }
  let(:member_role) { Role.create!(role_name: "Member") }
  let(:alumni_role) { Role.create!(role_name: "Alumni") }
  let(:visitor_role) { Role.create!(role_name: "Visitor") }

  let(:admin_user) { User.create!(email: "admin@test.com", first_name: "Admin", last_name: "User", role: admin_role) }
  let(:member_user) { User.create!(email: "member@test.com", first_name: "Member", last_name: "User", role: member_role) }
  let(:alumni_user) { User.create!(email: "alumni@test.com", first_name: "Alumni", last_name: "User", role: alumni_role) }
  let(:visitor_user) { User.create!(email: "visitor@test.com", first_name: "Visitor", last_name: "User", role: visitor_role) }

  let!(:general_chatroom) { Chatroom.create!(chatroom_name: "general") }
  let!(:announcements_chatroom) { Chatroom.create!(chatroom_name: "announcements") }
  let!(:alumni_chatroom) { Chatroom.create!(chatroom_name: "alumni") }

  before do
    [ admin_role, member_role, alumni_role, visitor_role ].each do |role|
      ChatroomMembership.create!(chatroom: general_chatroom, role: role)
      ChatroomMembership.create!(chatroom: announcements_chatroom, role: role)
    end

    ChatroomMembership.create!(chatroom: alumni_chatroom, role: admin_role)
    ChatroomMembership.create!(chatroom: alumni_chatroom, role: alumni_role)
  end

  scenario "Admin sees all three preset chatrooms" do
    login_as(admin_user, scope: :user)
    visit chatrooms_path

    expect(page).to have_content("General")
    expect(page).to have_content("Announcements")
    expect(page).to have_content("Alumni")
  end

  scenario "Member sees only general and announcements chatrooms" do
    login_as(member_user, scope: :user)
    visit chatrooms_path

    expect(page).to have_content("General")
    expect(page).to have_content("Announcements")
    expect(page).not_to have_content("Alumni")
  end

  scenario "Alumni user sees all three chatrooms" do
    login_as(alumni_user, scope: :user)
    visit chatrooms_path

    expect(page).to have_content("General")
    expect(page).to have_content("Announcements")
    expect(page).to have_content("Alumni")
  end

  scenario "Visitor sees only general and announcements chatrooms" do
    login_as(visitor_user, scope: :user)
    visit chatrooms_path

    expect(page).to have_content("General")
    expect(page).to have_content("Announcements")
    expect(page).not_to have_content("Alumni")
  end

  scenario "Admin can post in announcements chatroom" do
    login_as(admin_user, scope: :user)
    visit chatroom_path(announcements_chatroom)

    expect(page).to have_field("message[message_context]")
    expect(page).to have_button("Send")
  end

  scenario "Alumni can post in alumni chatroom" do
    login_as(alumni_user, scope: :user)
    visit chatroom_path(alumni_chatroom)

    expect(page).to have_field("message[message_context]")
    expect(page).to have_button("Send")
  end

  scenario "There is no create new chatroom button" do
    login_as(admin_user, scope: :user)
    visit chatrooms_path

    expect(page).not_to have_link("New Chatroom")
    expect(page).not_to have_button("Create Chatroom")
  end

  scenario "There is no delete chatroom button" do
    login_as(admin_user, scope: :user)
    visit chatroom_path(general_chatroom)

    expect(page).not_to have_button("Delete Chatroom")
    expect(page).not_to have_link("Delete")
  end

  scenario "Chatrooms index only shows the three preset chatrooms" do
    # Create an extra chatroom that shouldn't appear
    other_chatroom = Chatroom.create!(chatroom_name: "secret")
    ChatroomMembership.create!(chatroom: other_chatroom, role: admin_role)

    login_as(admin_user, scope: :user)
    visit chatrooms_path

    expect(page).to have_content("General")
    expect(page).to have_content("Announcements")
    expect(page).to have_content("Alumni")
    expect(page).not_to have_content("Secret")
  end
end
