# spec/models/user_spec.rb
require 'rails_helper'

RSpec.describe User, type: :model do
  let(:admin_role) { Role.create!(role_name: "Admin") }
  let(:member_role) { Role.create!(role_name: "Member") }
  let(:admin_user) { User.create!(email: "admin@test.com", first_name: "Admin", last_name: "User", role: admin_role) }
  let(:member_user) { User.create!(email: "member@test.com", first_name: "Member", last_name: "User", role: member_role) }

  describe "associations" do
    it "has many user_timeouts" do
      association = User.reflect_on_association(:user_timeouts)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
    end

    it "has many issued_timeouts" do
      association = User.reflect_on_association(:issued_timeouts)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:class_name]).to eq('UserTimeout')
      expect(association.options[:foreign_key]).to eq('issued_by')
      expect(association.options[:dependent]).to eq(:nullify)
    end

    it "has many reviewed_flags" do
      association = User.reflect_on_association(:reviewed_flags)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:class_name]).to eq('MessageFlag')
      expect(association.options[:foreign_key]).to eq('reviewed_by')
      expect(association.options[:dependent]).to eq(:nullify)
    end
  end

  describe "#admin?" do
    it "returns true for admin users" do
      expect(admin_user.admin?).to be true
    end

    it "returns false for non-admin users" do
      expect(member_user.admin?).to be false
    end

    it "returns false when role is nil" do
      user = User.new(email: "test@test.com", first_name: "Test", last_name: "User")
      expect(user.admin?).to be false
    end
  end

  describe "#timed_out?" do
    it "returns true when user has an active timeout" do
      UserTimeout.create!(
        user: member_user,
        timeout_start: 1.hour.ago,
        timeout_end: 1.hour.from_now,
        issued_by: admin_user.id
      )
      expect(member_user.timed_out?).to be true
    end

    it "returns false when user has no timeouts" do
      expect(member_user.timed_out?).to be false
    end

    it "returns false when user's timeout has expired" do
      UserTimeout.create!(
        user: member_user,
        timeout_start: 2.hours.ago,
        timeout_end: 1.hour.ago,
        issued_by: admin_user.id
      )
      expect(member_user.timed_out?).to be false
    end

    it "returns false when user's timeout has not started yet" do
      UserTimeout.create!(
        user: member_user,
        timeout_start: 1.hour.from_now,
        timeout_end: 2.hours.from_now,
        issued_by: admin_user.id
      )
      expect(member_user.timed_out?).to be false
    end
  end

  describe "#active_timeout" do
    it "returns the active timeout" do
      timeout = UserTimeout.create!(
        user: member_user,
        timeout_start: 1.hour.ago,
        timeout_end: 1.hour.from_now,
        issued_by: admin_user.id
      )
      expect(member_user.active_timeout).to eq(timeout)
    end

    it "returns nil when user has no active timeout" do
      expect(member_user.active_timeout).to be_nil
    end

    it "returns the first active timeout when multiple exist" do
      timeout1 = UserTimeout.create!(
        user: member_user,
        timeout_start: 2.hours.ago,
        timeout_end: 2.hours.from_now,
        issued_by: admin_user.id
      )

      UserTimeout.create!(
        user: member_user,
        timeout_start: 1.hour.ago,
        timeout_end: 1.hour.from_now,
        issued_by: admin_user.id
      )

      expect(member_user.active_timeout).to eq(timeout1)
    end
  end

  describe "#timeout_until" do
    it "returns the timeout_end of the active timeout" do
      timeout = UserTimeout.create!(
        user: member_user,
        timeout_start: 1.hour.ago,
        timeout_end: 1.hour.from_now,
        issued_by: admin_user.id
      )
      expect(member_user.timeout_until).to eq(timeout.timeout_end)
    end

    it "returns nil when user has no active timeout" do
      expect(member_user.timeout_until).to be_nil
    end
  end

  describe "#full_name" do
    it "returns the full name of the user" do
      expect(member_user.full_name).to eq("Member User")
    end
  end
end
