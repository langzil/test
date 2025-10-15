require 'rails_helper'

RSpec.describe "events/index", type: :view do
  before do
    assign(:current_events, [
      create(:event, event_name: "Event One", event_location: "Loc A", event_info: "Info A", event_finish: 1.day.from_now),
      create(:event, event_name: "Event Two", event_location: "Loc B", event_info: "Info B", event_finish: 2.days.from_now)
    ])
    assign(:past_events, [])
  end

  it "renders a list of events" do
    render
    expect(rendered).to match(/Event One/)
    expect(rendered).to match(/Loc A/)
    expect(rendered).to match(/Event Two/)
    expect(rendered).to match(/Loc B/)
  end
end