require 'rails_helper'

RSpec.describe "events/index", type: :view do
  before do
    assign(:current_events, [
      create(:event, event_name: "Event One", event_location: "Loc A", event_info: "Info A"),
      create(:event, event_name: "Event Two", event_location: "Loc B", event_info: "Info B")
    ])
    assign(:past_events, [])

    allow(view).to receive(:user_signed_in?).and_return(false)
    allow(view).to receive(:current_user).and_return(nil)
  end

  it "renders a list of events" do
    render
    expect(rendered).to match(/Event One/)
    expect(rendered).to match(/Loc A/)
    expect(rendered).to match(/Event Two/)
    expect(rendered).to match(/Loc B/)
  end
end
