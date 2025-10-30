require 'rails_helper'

RSpec.describe "/events", type: :request do
  include Warden::Test::Helpers

  before do
    Role.find_or_create_by!(role_name: "Admin")
    Role.find_or_create_by!(role_name: "Member")
  end

  let!(:admin) { User.create!(email: "admin@example.com", uid: "12345", first_name: "Test", last_name: "Admin", role: Role.find_by(role_name: "Admin")) }

  before do
    login_as(admin, scope: :user)
  end

  after do
    Warden.test_reset!
  end

  let(:valid_attributes)   { attributes_for(:event) }
  let(:invalid_attributes) do
    {
      event_name:     "",
      event_location: "",
      event_info:     "",
      event_type:     "",
      event_start:    nil,
      event_finish:   nil,
      event_points:   nil
    }
  end

  describe "GET /index" do
    it "renders a successful response" do
      create(:event)
      get events_path
      expect(response).to be_successful
    end
  end

  describe "GET /show" do
    it "renders a successful response" do
      event = create(:event)
      get event_path(event)
      expect(response).to be_successful
    end
  end

  describe "GET /new" do
    it "renders a successful response" do
      get new_event_path
      expect(response).to be_successful
    end
  end

  describe "GET /edit" do
    it "renders a successful response" do
      event = create(:event)
      get edit_event_path(event)
      expect(response).to be_successful
    end
  end

  describe "POST /create" do
    context "with valid parameters" do
      it "creates a new Event" do
        expect {
          post events_path, params: { event: valid_attributes }
        }.to change(Event, :count).by(1)
      end

      it "redirects to the created event" do
        post events_path, params: { event: valid_attributes }
        expect(response).to redirect_to(event_url(Event.last))
      end
    end

    context "with invalid parameters" do
      it "does not create a new Event" do
        expect {
          post events_path, params: { event: invalid_attributes }
        }.not_to change(Event, :count)
      end

      it "renders a response with 422 (new template)" do
        post events_path, params: { event: invalid_attributes }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe "PATCH /update" do
    context "with valid parameters" do
      let(:new_attributes) do
        { event_name: "Updated Name", event_points: 20, event_location: "Auditorium" }
      end

      it "updates the requested event" do
        event = create(:event)
        patch event_path(event), params: { event: new_attributes }
        event.reload
        expect(event.event_name).to eq("Updated Name")
        expect(event.event_points).to eq(20)
        expect(event.event_location).to eq("Auditorium")
      end

      it "redirects to the event" do
        event = create(:event)
        patch event_path(event), params: { event: new_attributes }
        event.reload
        expect(response).to redirect_to(event_url(event))
      end
    end

    context "with invalid parameters" do
      it "renders a response with 422 (edit template)" do
        event = create(:event)
        patch event_path(event), params: { event: invalid_attributes }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe "DELETE /destroy" do
    it "destroys the requested event" do
      event = create(:event)
      expect {
        delete event_path(event)
      }.to change(Event, :count).by(-1)
    end

    it "redirects to the events list" do
      event = create(:event)
      delete event_path(event)
      expect(response).to redirect_to(events_url)
    end
  end
end
