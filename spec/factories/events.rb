FactoryBot.define do
  factory :event do
    event_name      { "Sample Event" }
    event_location  { "Sample Hall" }
    event_info      { "MyText" }
    event_type      { "Social" }          
    event_start     { Time.zone.now + 1.day }
    event_finish    { Time.zone.now + 1.day + 2.hours }
    event_points    { 10 }
  end
end
