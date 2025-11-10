# spec/models/message_spec.rb
require 'rails_helper'

RSpec.describe Message, type: :model do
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
    it "belongs to chatroom" do
      association = Message.reflect_on_association(:chatroom)
      expect(association.macro).to eq(:belongs_to)
    end

    it "belongs to user" do
      association = Message.reflect_on_association(:user)
      expect(association.macro).to eq(:belongs_to)
    end

    it "has many message_flags" do
      association = Message.reflect_on_association(:message_flags)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
    end
  end

  describe "validations" do
    it "requires chatroom_id" do
      message = Message.new(user: member_user, message_context: "Test")
      expect(message).not_to be_valid
      expect(message.errors[:chatroom_id]).to include("can't be blank")
    end

    it "requires user_id" do
      message = Message.new(chatroom: chatroom, message_context: "Test")
      expect(message).not_to be_valid
      expect(message.errors[:user_id]).to include("can't be blank")
    end

    it "requires message_context" do
      message = Message.new(chatroom: chatroom, user: member_user)
      expect(message).not_to be_valid
      expect(message.errors[:message_context]).to include("can't be blank")
    end

    it "is valid with all required attributes" do
      expect(message).to be_valid
    end
  end

  describe "scopes" do
    let!(:old_message) do
      Message.create!(
        chatroom: chatroom,
        user: member_user,
        message_context: "Old message",
        created_at: 2.days.ago
      )
    end

    let!(:new_message) do
      Message.create!(
        chatroom: chatroom,
        user: member_user,
        message_context: "New message",
        created_at: 1.day.ago
      )
    end

    describe ".recent" do
      it "orders messages by created_at descending" do
        messages = Message.recent
        expect(messages.first).to eq(new_message)
        expect(messages.last).to eq(old_message)
      end
    end

    describe ".oldest_first" do
      it "orders messages by created_at ascending" do
        messages = Message.oldest_first
        expect(messages.first).to eq(old_message)
        expect(messages.last).to eq(new_message)
      end
    end

    describe ".expired" do
      let!(:expired_message) do
        Message.create!(
          chatroom: chatroom,
          user: member_user,
          message_context: "Very old message",
          created_at: 366.days.ago
        )
      end

      it "returns messages older than 365 days" do
        expect(Message.expired).to include(expired_message)
        expect(Message.expired).not_to include(old_message)
        expect(Message.expired).not_to include(new_message)
      end
    end

    describe ".flagged" do
      let!(:flagged_message) do
        msg = Message.create!(
          chatroom: chatroom,
          user: member_user,
          message_context: "Flagged message"
        )
        MessageFlag.create!(
          message: msg,
          reason: "Inappropriate",
          flagged_at: Time.current
        )
        msg
      end

      it "returns only messages that have been flagged" do
        expect(Message.flagged).to include(flagged_message)
        expect(Message.flagged).not_to include(message)
      end

      it "returns distinct messages even if flagged multiple times" do
        MessageFlag.create!(
          message: flagged_message,
          reason: "Another reason",
          flagged_at: Time.current
        )
        expect(Message.flagged.count).to eq(1)
      end
    end
  end

  describe "#sender_name" do
    it "returns the full name of the message sender" do
      expect(message.sender_name).to eq("Member User")
    end
  end

  describe "#flagged?" do
    it "returns true when message has flags" do
      MessageFlag.create!(
        message: message,
        reason: "Test reason",
        flagged_at: Time.current
      )
      expect(message.flagged?).to be true
    end

    it "returns false when message has no flags" do
      expect(message.flagged?).to be false
    end
  end

  describe "#pending_flags_count" do
    it "returns the number of pending (unreviewed) flags" do
      MessageFlag.create!(
        message: message,
        reason: "First flag",
        flagged_at: Time.current
      )
      MessageFlag.create!(
        message: message,
        reason: "Second flag",
        flagged_at: Time.current
      )
      expect(message.pending_flags_count).to eq(2)
    end

    it "does not count reviewed flags" do
      MessageFlag.create!(
        message: message,
        reason: "Pending flag",
        flagged_at: Time.current
      )
      MessageFlag.create!(
        message: message,
        reason: "Reviewed flag",
        flagged_at: Time.current,
        reviewed_by: admin_user.id
      )
      expect(message.pending_flags_count).to eq(1)
    end

    it "returns 0 when message has no flags" do
      expect(message.pending_flags_count).to eq(0)
    end
  end
end
