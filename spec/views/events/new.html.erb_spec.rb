require 'rails_helper'

RSpec.describe "events/new", type: :view do
  before do
    assign(:event, build(:event))
  end

  it "renders new event form" do
    render
    expect(rendered).to have_selector("form[action='#{events_path}'][method='post']")
    expect(rendered).to have_field("event[event_name]")
    expect(rendered).to have_field("event[event_location]")
    expect(rendered).to have_field("event[event_info]")
  end
end
