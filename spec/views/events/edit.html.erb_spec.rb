require 'rails_helper'

RSpec.describe "events/edit", type: :view do
  before do
    assign(:event, create(:event))
  end

  it "renders the edit event form" do
    render
    expect(rendered).to have_selector("form[action='#{event_path(assigns(:event))}'][method='post']")
    expect(rendered).to have_field("event[event_name]", with: assigns(:event).event_name)
  end
end
