# spec/models/user_timeout_spec.rb
require 'rails_helper'

RSpec.describe UserTimeout, type: :model do
  let(:admin_role) { Role.create!(role_name: "Admin") }
  let(:member_role) { Role.create!(role_name: "Member") }
  let(:admin_user) { User.create!(email: "admin@test.com", first_name: "Admin", last_name: "User", role: admin_role) }
  let(:member_user) { User.create!(email: "member@test.com", first_name: "Member", last_name: "User", role: member_role) }

  describe "associations" do
    it "belongs to user" do
      association = UserTimeout.reflect_on_association(:user)
      expect(association.macro).to eq(:belongs_to)
    end

    it "belongs to issuer (User)" do
      association = UserTimeout.reflect_on_association(:issuer)
      expect(association.macro).to eq(:belongs_to)
      expect(association.options[:class_name]).to eq('User')
      expect(association.options[:foreign_key]).to eq('issued_by')
    end
  end

  describe "validations" do
    it "requires timeout_start" do
      timeout = UserTimeout.new(
        user: member_user,
        timeout_end: 1.hour.from_now,
        issued_by: admin_user.id
      )
      expect(timeout).not_to be_valid
      expect(timeout.errors[:timeout_start]).to include("can't be blank")
    end

    it "requires timeout_end" do
      timeout = UserTimeout.new(
        user: member_user,
        timeout_start: Time.current,
        issued_by: admin_user.id
      )
      expect(timeout).not_to be_valid
      expect(timeout.errors[:timeout_end]).to include("can't be blank")
    end

    it "requires issued_by" do
      timeout = UserTimeout.new(
        user: member_user,
        timeout_start: Time.current,
        timeout_end: 1.hour.from_now
      )
      expect(timeout).not_to be_valid
      expect(timeout.errors[:issued_by]).to include("can't be blank")
    end

    it "requires timeout_end to be after timeout_start" do
      timeout = UserTimeout.new(
        user: member_user,
        timeout_start: 1.hour.from_now,
        timeout_end: Time.current,
        issued_by: admin_user.id
      )
      expect(timeout).not_to be_valid
      expect(timeout.errors[:timeout_end]).to include("must be after timeout start")
    end

    it "is valid with proper attributes" do
      timeout = UserTimeout.new(
        user: member_user,
        timeout_start: Time.current,
        timeout_end: 1.hour.from_now,
        issued_by: admin_user.id
      )
      expect(timeout).to be_valid
    end
  end

  describe "scopes" do
    let!(:active_timeout) do
      UserTimeout.create!(
        user: member_user,
        timeout_start: 1.hour.ago,
        timeout_end: 1.hour.from_now,
        issued_by: admin_user.id
      )
    end

    let!(:expired_timeout) do
      other_user = User.create!(email: "other@test.com", first_name: "Other", last_name: "User", role: member_role)
      UserTimeout.create!(
        user: other_user,
        timeout_start: 2.hours.ago,
        timeout_end: 1.hour.ago,
        issued_by: admin_user.id
      )
    end

    describe ".active" do
      it "returns only active timeouts" do
        expect(UserTimeout.active).to include(active_timeout)
        expect(UserTimeout.active).not_to include(expired_timeout)
      end
    end

    describe ".expired" do
      it "returns only expired timeouts" do
        expect(UserTimeout.expired).to include(expired_timeout)
        expect(UserTimeout.expired).not_to include(active_timeout)
      end
    end
  end

  describe "#active?" do
    it "returns true when timeout is currently active" do
      timeout = UserTimeout.create!(
        user: member_user,
        timeout_start: 1.hour.ago,
        timeout_end: 1.hour.from_now,
        issued_by: admin_user.id
      )
      expect(timeout.active?).to be true
    end

    it "returns false when timeout has expired" do
      timeout = UserTimeout.create!(
        user: member_user,
        timeout_start: 2.hours.ago,
        timeout_end: 1.hour.ago,
        issued_by: admin_user.id
      )
      expect(timeout.active?).to be false
    end

    it "returns false when timeout has not started yet" do
      timeout = UserTimeout.create!(
        user: member_user,
        timeout_start: 1.hour.from_now,
        timeout_end: 2.hours.from_now,
        issued_by: admin_user.id
      )
      expect(timeout.active?).to be false
    end
  end

  describe "#duration_in_minutes" do
    it "returns the duration of the timeout in minutes" do
      timeout = UserTimeout.create!(
        user: member_user,
        timeout_start: Time.current,
        timeout_end: 30.minutes.from_now,
        issued_by: admin_user.id
      )
      expect(timeout.duration_in_minutes).to eq(30)
    end

    it "calculates correct duration for longer timeouts" do
      timeout = UserTimeout.create!(
        user: member_user,
        timeout_start: Time.current,
        timeout_end: 2.hours.from_now,
        issued_by: admin_user.id
      )
      expect(timeout.duration_in_minutes).to eq(120)
    end
  end
end
