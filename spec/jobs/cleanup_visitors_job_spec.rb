require 'rails_helper'

RSpec.describe CleanupVisitorsJob, type: :job do
  let(:visitor_role) { Role.find_or_create_by!(role_name: "Visitor") }
  let(:member_role) { Role.find_or_create_by!(role_name: "Member") }

  describe '#perform' do
    context 'when there are old visitor accounts' do
      let!(:old_visitor1) do
        User.create!(
          email: 'old.visitor1@example.com',
          first_name: 'Old',
          last_name: 'Visitor1',
          uid: 'old_visitor_1',
          role: visitor_role,
          updated_at: 25.hours.ago
        )
      end

      let!(:old_visitor2) do
        User.create!(
          email: 'old.visitor2@example.com',
          first_name: 'Old',
          last_name: 'Visitor2',
          uid: 'old_visitor_2',
          role: visitor_role,
          updated_at: 48.hours.ago
        )
      end

      it 'deletes visitor accounts older than 24 hours' do
        expect { CleanupVisitorsJob.perform_now }.to change(User, :count).by(-2)
      end

      it 'removes the specific old visitors from the database' do
        CleanupVisitorsJob.perform_now
        expect(User.exists?(old_visitor1.id)).to be false
        expect(User.exists?(old_visitor2.id)).to be false
      end

      it 'logs the cleanup action' do
        allow(Rails.logger).to receive(:info)
        CleanupVisitorsJob.perform_now
        expect(Rails.logger).to have_received(:info).with(/Deleting 2 visitor account\(s\)/)
        expect(Rails.logger).to have_received(:info).with(/Successfully deleted 2 visitor account\(s\)/)
      end
    end

    context 'when there are recent visitor accounts' do
      let!(:recent_visitor) do
        User.create!(
          email: 'recent.visitor@example.com',
          first_name: 'Recent',
          last_name: 'Visitor',
          uid: 'recent_visitor',
          role: visitor_role,
          updated_at: 12.hours.ago
        )
      end

      it 'does not delete visitor accounts younger than 24 hours' do
        expect { CleanupVisitorsJob.perform_now }.not_to change(User, :count)
      end

      it 'keeps the recent visitor in the database' do
        CleanupVisitorsJob.perform_now
        expect(User.exists?(recent_visitor.id)).to be true
      end

      it 'logs that no cleanup was needed' do
        allow(Rails.logger).to receive(:info)
        CleanupVisitorsJob.perform_now
        expect(Rails.logger).to have_received(:info).with(/No visitor accounts to clean up/)
      end
    end

    context 'when there are old accounts with other roles' do
      let!(:old_member) do
        User.create!(
          email: 'old.member@example.com',
          first_name: 'Old',
          last_name: 'Member',
          uid: 'old_member',
          role: member_role,
          updated_at: 48.hours.ago
        )
      end

      it 'does not delete non-visitor accounts' do
        expect { CleanupVisitorsJob.perform_now }.not_to change(User, :count)
      end

      it 'keeps the old member account in the database' do
        CleanupVisitorsJob.perform_now
        expect(User.exists?(old_member.id)).to be true
      end
    end

    context 'when there are mixed old and recent visitors and members' do
      let!(:old_visitor) do
        User.create!(
          email: 'old.visitor@example.com',
          first_name: 'Old',
          last_name: 'Visitor',
          uid: 'old_visitor',
          role: visitor_role,
          updated_at: 25.hours.ago
        )
      end

      let!(:recent_visitor) do
        User.create!(
          email: 'recent.visitor@example.com',
          first_name: 'Recent',
          last_name: 'Visitor',
          uid: 'recent_visitor',
          role: visitor_role,
          updated_at: 12.hours.ago
        )
      end

      let!(:old_member) do
        User.create!(
          email: 'old.member@example.com',
          first_name: 'Old',
          last_name: 'Member',
          uid: 'old_member',
          role: member_role,
          updated_at: 48.hours.ago
        )
      end

      it 'only deletes old visitors, not recent visitors or members' do
        expect { CleanupVisitorsJob.perform_now }.to change(User, :count).by(-1)
      end

      it 'deletes only the old visitor' do
        CleanupVisitorsJob.perform_now
        expect(User.exists?(old_visitor.id)).to be false
        expect(User.exists?(recent_visitor.id)).to be true
        expect(User.exists?(old_member.id)).to be true
      end
    end

    context 'when the Visitor role does not exist' do
      before do
        Role.find_by(role_name: "Visitor")&.destroy
      end

      it 'does not raise an error' do
        expect { CleanupVisitorsJob.perform_now }.not_to raise_error
      end

      it 'does not delete any users' do
        expect { CleanupVisitorsJob.perform_now }.not_to change(User, :count)
      end
    end

    context 'when there are no users in the database' do
      before do
        # Ensure visitor role exists before destroying users
        visitor_role
        # Destroy all users but keep the visitor role for the job
        User.destroy_all
      end

      it 'does not raise an error' do
        expect { CleanupVisitorsJob.perform_now }.not_to raise_error
      end

      it 'logs that no cleanup was needed' do
        allow(Rails.logger).to receive(:info)
        CleanupVisitorsJob.perform_now
        expect(Rails.logger).to have_received(:info).with(/No visitor accounts to clean up/)
      end
    end

    context 'when visitors have associated data' do
      let!(:visitor_with_data) do
        User.create!(
          email: 'visitor.with.data@example.com',
          first_name: 'Visitor',
          last_name: 'WithData',
          uid: 'visitor_with_data',
          role: visitor_role,
          updated_at: 25.hours.ago
        )
      end

      before do
        # Create an attendance record for the visitor
        event = Event.create!(
          event_name: 'Test Event',
          event_location: 'Test Location',
          event_info: 'Test event information',
          event_start: Time.current,
          event_finish: 1.hour.from_now,
          event_type: 'General meeting',
          event_points: 10,
          is_public: true
        )
        Attendance.create!(user: visitor_with_data, event: event)
      end

      it 'deletes the visitor and their associated data' do
        expect { CleanupVisitorsJob.perform_now }.to change(User, :count).by(-1)
        expect(User.exists?(visitor_with_data.id)).to be false
      end
    end
  end
end
