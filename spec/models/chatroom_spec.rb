# spec/models/chatroom_spec.rb
require 'rails_helper'

RSpec.describe Chatroom, type: :model do
  let(:admin_role) { Role.create!(role_name: "Admin") }
  let(:member_role) { Role.create!(role_name: "Member") }
  let(:alumni_role) { Role.create!(role_name: "Alumni") }
  let(:visitor_role) { Role.create!(role_name: "Visitor") }

  let(:admin_user) { User.create!(email: "admin@test.com", first_name: "Admin", last_name: "User", role: admin_role) }
  let(:member_user) { User.create!(email: "member@test.com", first_name: "Member", last_name: "User", role: member_role) }
  let(:alumni_user) { User.create!(email: "alumni@test.com", first_name: "Alumni", last_name: "User", role: alumni_role) }

  describe "validations" do
    it "requires a chatroom_name" do
      chatroom = Chatroom.new(chatroom_name: nil)
      expect(chatroom).not_to be_valid
      expect(chatroom.errors[:chatroom_name]).to include("can't be blank")
    end

    it "requires a unique chatroom_name" do
      Chatroom.create!(chatroom_name: "general")
      duplicate = Chatroom.new(chatroom_name: "general")
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:chatroom_name]).to include("has already been taken")
    end
  end

  describe "associations" do
    it "has many chatroom_memberships" do
      association = Chatroom.reflect_on_association(:chatroom_memberships)
      expect(association.macro).to eq(:has_many)
    end

    it "has many roles through chatroom_memberships" do
      association = Chatroom.reflect_on_association(:roles)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:through]).to eq(:chatroom_memberships)
    end

    it "has many messages" do
      association = Chatroom.reflect_on_association(:messages)
      expect(association.macro).to eq(:has_many)
    end
  end

  describe "#announcements_only?" do
    it "returns true for announcements chatroom" do
      chatroom = Chatroom.create!(chatroom_name: "announcements")
      expect(chatroom.announcements_only?).to be true
    end

    it "returns false for general chatroom" do
      chatroom = Chatroom.create!(chatroom_name: "general")
      expect(chatroom.announcements_only?).to be false
    end

    it "returns false for alumni chatroom" do
      chatroom = Chatroom.create!(chatroom_name: "alumni")
      expect(chatroom.announcements_only?).to be false
    end
  end

  describe "#user_can_post?" do
    context "in announcements chatroom" do
      let(:announcements) { Chatroom.create!(chatroom_name: "announcements") }

      it "allows admins to post" do
        expect(announcements.user_can_post?(admin_user)).to be true
      end

      it "does not allow members to post" do
        expect(announcements.user_can_post?(member_user)).to be false
      end

      it "does not allow alumni to post" do
        expect(announcements.user_can_post?(alumni_user)).to be false
      end

      it "returns false for nil user" do
        expect(announcements.user_can_post?(nil)).to be false
      end
    end

    context "in general chatroom" do
      let(:general) { Chatroom.create!(chatroom_name: "general") }

      it "allows admins to post" do
        expect(general.user_can_post?(admin_user)).to be true
      end

      it "allows members to post" do
        expect(general.user_can_post?(member_user)).to be true
      end

      it "allows alumni to post" do
        expect(general.user_can_post?(alumni_user)).to be true
      end

      it "returns false for nil user" do
        expect(general.user_can_post?(nil)).to be false
      end
    end

    context "in alumni chatroom" do
      let(:alumni_chatroom) { Chatroom.create!(chatroom_name: "alumni") }

      it "allows admins to post" do
        expect(alumni_chatroom.user_can_post?(admin_user)).to be true
      end

      it "allows alumni to post" do
        expect(alumni_chatroom.user_can_post?(alumni_user)).to be true
      end

      it "allows members to post" do
        expect(alumni_chatroom.user_can_post?(member_user)).to be true
      end
    end
  end

  describe "#display_name" do
    it "capitalizes the chatroom name" do
      chatroom = Chatroom.create!(chatroom_name: "general")
      expect(chatroom.display_name).to eq("General")
    end

    it "works with announcements" do
      chatroom = Chatroom.create!(chatroom_name: "announcements")
      expect(chatroom.display_name).to eq("Announcements")
    end

    it "works with alumni" do
      chatroom = Chatroom.create!(chatroom_name: "alumni")
      expect(chatroom.display_name).to eq("Alumni")
    end
  end
end
