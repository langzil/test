# spec/models/message_flag_spec.rb
require 'rails_helper'

RSpec.describe MessageFlag, type: :model do
  let(:admin_role) { Role.create!(role_name: "Admin") }
  let(:member_role) { Role.create!(role_name: "Member") }
  let(:admin_user) { User.create!(email: "admin@test.com", first_name: "Admin", last_name: "User", role: admin_role) }
  let(:member_user) { User.create!(email: "member@test.com", first_name: "Member", last_name: "User", role: member_role) }
  let(:chatroom) { Chatroom.create!(chatroom_name: "general") }
  let(:message) do
    Message.create!(
      chatroom: chatroom,
      user: member_user,
      message_context: "Test message"
    )
  end

  describe "associations" do
    it "belongs to message" do
      association = MessageFlag.reflect_on_association(:message)
      expect(association.macro).to eq(:belongs_to)
    end

    it "belongs to reviewer (User)" do
      association = MessageFlag.reflect_on_association(:reviewer)
      expect(association.macro).to eq(:belongs_to)
      expect(association.options[:class_name]).to eq('User')
      expect(association.options[:foreign_key]).to eq('reviewed_by')
      expect(association.options[:optional]).to be true
    end
  end

  describe "validations" do
    it "requires reason" do
      flag = MessageFlag.new(
        message: message,
        flagged_at: Time.current
      )
      expect(flag).not_to be_valid
      expect(flag.errors[:reason]).to include("can't be blank")
    end

    it "requires flagged_at" do
      flag = MessageFlag.new(
        message: message,
        reason: "Inappropriate content"
      )
      expect(flag).not_to be_valid
      expect(flag.errors[:flagged_at]).to include("can't be blank")
    end

    it "requires reason to be at least 3 characters" do
      flag = MessageFlag.new(
        message: message,
        reason: "ab",
        flagged_at: Time.current
      )
      expect(flag).not_to be_valid
      expect(flag.errors[:reason]).to include("is too short (minimum is 3 characters)")
    end

    it "requires reason to be at most 500 characters" do
      flag = MessageFlag.new(
        message: message,
        reason: "a" * 501,
        flagged_at: Time.current
      )
      expect(flag).not_to be_valid
      expect(flag.errors[:reason]).to include("is too long (maximum is 500 characters)")
    end

    it "is valid with proper attributes" do
      flag = MessageFlag.new(
        message: message,
        reason: "Inappropriate content",
        flagged_at: Time.current
      )
      expect(flag).to be_valid
    end
  end

  describe "scopes" do
    let!(:pending_flag) do
      MessageFlag.create!(
        message: message,
        reason: "Spam content",
        flagged_at: Time.current
      )
    end

    let!(:reviewed_flag) do
      other_message = Message.create!(
        chatroom: chatroom,
        user: member_user,
        message_context: "Another message"
      )
      MessageFlag.create!(
        message: other_message,
        reason: "Offensive language",
        flagged_at: 1.hour.ago,
        reviewed_by: admin_user.id
      )
    end

    describe ".pending_review" do
      it "returns only unreviewed flags" do
        expect(MessageFlag.pending_review).to include(pending_flag)
        expect(MessageFlag.pending_review).not_to include(reviewed_flag)
      end
    end

    describe ".reviewed" do
      it "returns only reviewed flags" do
        expect(MessageFlag.reviewed).to include(reviewed_flag)
        expect(MessageFlag.reviewed).not_to include(pending_flag)
      end
    end

    describe ".recent" do
      it "orders flags by flagged_at descending" do
        flags = MessageFlag.recent
        expect(flags.first).to eq(pending_flag)
        expect(flags.last).to eq(reviewed_flag)
      end
    end
  end

  describe "#reviewed?" do
    it "returns true when flag has been reviewed" do
      flag = MessageFlag.create!(
        message: message,
        reason: "Test reason",
        flagged_at: Time.current,
        reviewed_by: admin_user.id
      )
      expect(flag.reviewed?).to be true
    end

    it "returns false when flag has not been reviewed" do
      flag = MessageFlag.create!(
        message: message,
        reason: "Test reason",
        flagged_at: Time.current
      )
      expect(flag.reviewed?).to be false
    end
  end

  describe "#mark_as_reviewed" do
    it "sets the reviewed_by field" do
      flag = MessageFlag.create!(
        message: message,
        reason: "Test reason",
        flagged_at: Time.current
      )
      expect(flag.reviewed_by).to be_nil

      flag.mark_as_reviewed(admin_user)
      expect(flag.reload.reviewed_by).to eq(admin_user.id)
    end

    it "returns true on successful update" do
      flag = MessageFlag.create!(
        message: message,
        reason: "Test reason",
        flagged_at: Time.current
      )
      expect(flag.mark_as_reviewed(admin_user)).to be true
    end
  end
end
