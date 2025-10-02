# location: spec/unit/event_spec.rb
require 'rails_helper'

RSpec.describe Event, type: :model do
  let(:valid_attrs) do
    {
      event_name:      'YAF Kickoff',
      event_type:      Event::EVENT_TYPES.first, 
      event_location:  'MSC 2406',
      event_info:      'Meet the officers, free snacks!',
      event_start:     Time.zone.parse('2025-10-05 18:00'),
      event_finish:    Time.zone.parse('2025-10-05 19:30'),
      speaker_name:    'Dr. Rivera',              
      event_points:    10,
      is_public:       true
    }
  end

  describe 'validations & creation' do
    it 'is valid with valid attributes' do
      event = Event.new(valid_attrs)
      expect(event).to be_valid
    end

    it 'creates a record when valid' do
      expect { Event.create!(valid_attrs) }.to change { Event.count }.by(1)
    end

    it 'is invalid without an event_name' do
      event = Event.new(valid_attrs.merge(event_name: nil))
      expect(event).not_to be_valid
    end

    it 'is invalid without an event_type' do
      event = Event.new(valid_attrs.merge(event_type: nil))
      expect(event).not_to be_valid
    end

    it 'is invalid without an event_location' do
      event = Event.new(valid_attrs.merge(event_location: nil))
      expect(event).not_to be_valid
    end

    it 'is invalid without event_info' do
      event = Event.new(valid_attrs.merge(event_info: nil))
      expect(event).not_to be_valid
    end

    it 'is invalid without event_start' do
      event = Event.new(valid_attrs.merge(event_start: nil))
      expect(event).not_to be_valid
    end

    it 'is invalid without event_finish' do
      event = Event.new(valid_attrs.merge(event_finish: nil))
      expect(event).not_to be_valid
    end

    it 'is invalid with negative event_points' do
      event = Event.new(valid_attrs.merge(event_points: -1))
      expect(event).not_to be_valid
    end

    it 'is invalid when event_finish is before event_start' do
      event = Event.new(valid_attrs.merge(
        event_start:  Time.zone.parse('2025-10-05 19:30'),
        event_finish: Time.zone.parse('2025-10-05 18:00')
      ))
      expect(event).not_to be_valid
    end

    it 'is invalid if event_type is not in the allowed list' do
      event = Event.new(valid_attrs.merge(event_type: 'NotARealType'))
      # If you have inclusion validation; otherwise remove this test.
      expect(event).not_to be_valid
    end
  end
end
