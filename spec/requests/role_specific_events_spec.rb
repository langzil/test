require 'rails_helper'

RSpec.describe "Role-Specific Events Controller", type: :request do
  include Warden::Test::Helpers

  before do
    Role.find_or_create_by!(role_name: "Admin")
    Role.find_or_create_by!(role_name: "Member")
    Role.find_or_create_by!(role_name: "Alumni")
    Role.find_or_create_by!(role_name: "Visitor")
  end

  after do
    Warden.test_reset!
  end

  # Helper method to create users with specific roles
  def create_user_with_role(role_name)
    User.create!(
      email: "#{role_name.downcase}@example.com",
      first_name: "Test",
      last_name: role_name,
      uid: SecureRandom.uuid,
      role: Role.find_by(role_name: role_name)
    )
  end

  # Create test events
  let!(:public_event) do
    Event.create!(
      event_name: "Public Event",
      event_location: "MSC 101",
      event_info: "Open to everyone",
      event_type: "Social",
      event_start: 1.day.from_now,
      event_finish: 2.days.from_now,
      event_points: 10,
      is_public: true
    )
  end

  let!(:private_event) do
    Event.create!(
      event_name: "Private Event",
      event_location: "MSC 202",
      event_info: "Members only",
      event_type: "General meeting",
      event_start: 3.days.from_now,
      event_finish: 4.days.from_now,
      event_points: 15,
      is_public: false
    )
  end

  describe "GET /events (index)" do
    context "when logged in as Admin" do
      it "returns both public and private events" do
        admin = create_user_with_role("Admin")
        login_as(admin, scope: :user)

        get events_path
        expect(response).to be_successful
        expect(response.body).to include("Public Event")
        expect(response.body).to include("Private Event")
      end
    end

    context "when logged in as Member" do
      it "returns both public and private events" do
        member = create_user_with_role("Member")
        login_as(member, scope: :user)

        get events_path
        expect(response).to be_successful
        expect(response.body).to include("Public Event")
        expect(response.body).to include("Private Event")
      end
    end

    context "when logged in as Alumni" do
      it "returns both public and private events" do
        alumni = create_user_with_role("Alumni")
        login_as(alumni, scope: :user)

        get events_path
        expect(response).to be_successful
        expect(response.body).to include("Public Event")
        expect(response.body).to include("Private Event")
      end
    end

    context "when logged in as Visitor" do
      it "returns only public events" do
        visitor = create_user_with_role("Visitor")
        login_as(visitor, scope: :user)

        get events_path
        expect(response).to be_successful
        expect(response.body).to include("Public Event")
        expect(response.body).not_to include("Private Event")
      end
    end

    context "when not logged in" do
      it "returns only public events" do
        get events_path
        expect(response).to be_successful
        expect(response.body).to include("Public Event")
        expect(response.body).not_to include("Private Event")
      end
    end
  end

  describe "Instance variable assignments" do
    context "when logged in as Admin" do
      it "assigns all events to @current_events and @past_events" do
        admin = create_user_with_role("Admin")
        login_as(admin, scope: :user)

        get events_path

        expect(assigns(:current_events)).to include(public_event, private_event)
      end
    end

    context "when logged in as Visitor" do
      it "assigns only public events to @current_events and @past_events" do
        visitor = create_user_with_role("Visitor")
        login_as(visitor, scope: :user)

        get events_path

        expect(assigns(:current_events)).to include(public_event)
        expect(assigns(:current_events)).not_to include(private_event)
      end
    end

    context "when not logged in" do
      it "assigns only public events to @current_events and @past_events" do
        get events_path

        expect(assigns(:current_events)).to include(public_event)
        expect(assigns(:current_events)).not_to include(private_event)
      end
    end
  end
end
