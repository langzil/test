require 'rails_helper'

# This spec now tests the data integrity of the Admin model itself,
# not a login flow. It ensures the model's validations work as expected.

RSpec.describe Admin, type: :model do
  before do
    Role.find_or_create_by!(role_name: "Admin")
    Role.find_or_create_by!(role_name: "Member")
  end

  describe 'validations' do
    # Test Case 1: A valid record can be created.
    it 'is valid with valid attributes' do
      admin = User.new(
        email: 'test.admin@tamu.edu',
        first_name: 'Test Admin',
        last_name: 'User',
        uid: '123456789',
        avatar_url: 'https://example.com/avatar.png',
        role: Role.find_by(role_name: "Admin")
      )
      expect(admin).to be_valid
    end

    # Test Case 2: The email attribute is required.
    it 'is invalid without an email' do
      admin = User.new(email: nil, first_name: 'Nameless Admin', role: Role.find_by(role_name: "Admin"))
      expect(admin).not_to be_valid
      # This checks that an error message is present for the email field.
      expect(admin.errors[:email]).to include("can't be blank")
    end

    # Test Case 3: The email must be unique to prevent duplicate records.
    it 'is invalid with a duplicate email' do
      # Create the first valid admin record.
      User.create!(email: 'unique.admin@tamu.edu', first_name: 'First', last_name: 'Admin', role: Role.find_by(role_name: "Admin"))

      # Attempt to create a second admin with the same email.
      duplicate_admin = User.new(email: 'unique.admin@tamu.edu', first_name: 'Second Admin', role: Role.find_by(role_name: "Admin"))
      expect(duplicate_admin).not_to be_valid
      expect(duplicate_admin.errors[:email]).to include('has already been taken')
    end
  end
end

# The old tests for Admin model have been commented out as the Admin model is no longer used.

# RSpec.describe Admin, type: :model do
#   describe '.from_google' do
#     let(:email) { 'test@example.com' }
#     let(:full_name) { 'Test User' }
#     let(:uid) { '123456' }
#     let(:avatar_url) { 'https://example.com/avatar.jpg' }

#     context 'when admin does not exist' do
#       it 'creates a new admin' do
#         expect {
#           Admin.from_google(email: email, full_name: full_name, uid: uid, avatar_url: avatar_url)
#         }.to change(Admin, :count).by(1)
#       end

#       it 'sets the correct attributes' do
#         admin = Admin.from_google(email: email, full_name: full_name, uid: uid, avatar_url: avatar_url)

#         expect(admin.email).to eq(email)
#         expect(admin.full_name).to eq(full_name)
#         expect(admin.uid).to eq(uid)
#         expect(admin.avatar_url).to eq(avatar_url)
#       end
#     end

#     context 'when admin already exists' do
#       let!(:existing_admin) { Admin.create!(email: email, full_name: 'Old Name', uid: '999', avatar_url: 'old.jpg') }

#       it 'does not create a new admin' do
#         expect {
#           Admin.from_google(email: email, full_name: full_name, uid: uid, avatar_url: avatar_url)
#         }.not_to change(Admin, :count)
#       end

#       it 'returns the existing admin' do
#         admin = Admin.from_google(email: email, full_name: full_name, uid: uid, avatar_url: avatar_url)
#         expect(admin.id).to eq(existing_admin.id)
#       end
#     end
#   end
# end
