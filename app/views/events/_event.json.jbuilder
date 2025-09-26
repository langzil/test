json.extract! event, :id, :event_name, :time, :location, :description, :created_at, :updated_at
json.url event_url(event, format: :json)
