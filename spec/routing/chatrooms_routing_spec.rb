# spec/routing/chatrooms_routing_spec.rb
require 'rails_helper'

RSpec.describe "Chatrooms routing", type: :routing do
  describe "chatrooms routes" do
    it "routes to chatrooms#index" do
      expect(get: "/chatrooms").to route_to("chatrooms#index")
    end

    it "routes to chatrooms#show" do
      expect(get: "/chatrooms/1").to route_to("chatrooms#show", id: "1")
    end

    it "does not have a dedicated new route (new is treated as an id)" do
      # /chatrooms/new will match show with id="new" since we removed the new route
      expect(get: "/chatrooms/new").to route_to(
        controller: "chatrooms",
        action: "show",
        id: "new"
      )
    end

    it "does not route to chatrooms#create" do
      expect(post: "/chatrooms").not_to be_routable
    end

    it "does not route to chatrooms#edit" do
      expect(get: "/chatrooms/1/edit").not_to be_routable
    end

    it "does not route to chatrooms#update via PUT" do
      expect(put: "/chatrooms/1").not_to be_routable
    end

    it "does not route to chatrooms#update via PATCH" do
      expect(patch: "/chatrooms/1").not_to be_routable
    end

    it "does not route to chatrooms#destroy" do
      expect(delete: "/chatrooms/1").not_to be_routable
    end
  end

  describe "nested messages routes" do
    it "routes to messages#create" do
      expect(post: "/chatrooms/1/messages").to route_to(
        "messages#create",
        chatroom_id: "1"
      )
    end

    it "does not route to messages#index" do
      expect(get: "/chatrooms/1/messages").not_to be_routable
    end

    it "does not route to messages#show" do
      expect(get: "/chatrooms/1/messages/1").not_to be_routable
    end

    it "does not route to messages#new" do
      expect(get: "/chatrooms/1/messages/new").not_to be_routable
    end

    it "does not route to messages#edit" do
      expect(get: "/chatrooms/1/messages/1/edit").not_to be_routable
    end

    it "does not route to messages#update" do
      expect(put: "/chatrooms/1/messages/1").not_to be_routable
    end

    it "routes to messages#destroy" do
      expect(delete: "/chatrooms/1/messages/1").to route_to(
        "messages#destroy",
        chatroom_id: "1",
        id: "1"
      )
    end
  end
end
