# spec/routing/attendances_routing_spec.rb
require "rails_helper"

RSpec.describe Admin::AttendancesController, type: :routing do
  describe "routing" do
    it "routes /admin/attendances to #index" do
      expect(get: "/admin/attendances")
        .to route_to("admin/attendances#index")
    end

    it "routes /admin/attendances/users/:id to #details" do
      expect(get: "/admin/attendances/users/42")
        .to route_to("admin/attendances#details", id: "42")
    end

    it "does not expose public (non-admin) attendance routes" do
      expect(get:    "/attendances").not_to be_routable
      expect(get:    "/attendances/new").not_to be_routable
      expect(get:    "/attendances/1").not_to be_routable
      expect(get:    "/attendances/1/edit").not_to be_routable
      expect(post:   "/attendances").not_to be_routable
      expect(put:    "/attendances/1").not_to be_routable
      expect(patch:  "/attendances/1").not_to be_routable
      expect(delete: "/attendances/1").not_to be_routable
    end
  end
end
