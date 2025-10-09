require 'rails_helper'

RSpec.describe "events/edit", type: :view do
  let(:event) { create(:event) }

  before do
    assign(:event, event)
  end

  it "renders the edit event form" do
    render
    expect(rendered).to have_selector("form[action='#{event_path(event)}'][method='post']")
    expect(rendered).to have_field("event[event_name]", with: event.event_name)
  end
end
