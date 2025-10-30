require 'rails_helper'

RSpec.describe "events/show", type: :view do
  include Devise::Test::ControllerHelpers

  before do
    Role.find_or_create_by!(role_name: "Admin")
    Role.find_or_create_by!(role_name: "Member")

    admin_user = User.create!(
      email: "admin@example.com",
      uid: "admin_123",
      first_name: "Admin",
      last_name: "User",
      role: Role.find_by(role_name: "Admin")
    )

    sign_in admin_user
    assign(:event, create(:event, event_name: "Event Name", event_location: "Location", event_info: "Info"))

    allow(view).to receive(:current_user).and_return(nil)
  end

  it "renders attributes in <p>" do
    render
    expect(rendered).to match(/Event Name/)
    expect(rendered).to match(/Location/)
    expect(rendered).to match(/Info/)
  end
end
