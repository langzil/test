require 'rails_helper'

RSpec.describe "events/show", type: :view do
  before do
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
