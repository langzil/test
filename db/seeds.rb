# db/seeds.rb
roles = ["Member", "Admin", "Alumni", "Visitor"]
roles.each do |name|
  Role.find_or_create_by!(role_name: name)
end

# Find or create the user (won't error if already exists)
sophie = User.find_or_initialize_by(email: "smlamothe@tamu.edu")
sophie.first_name = "Sophie"
sophie.last_name = "Lamothe"
sophie.uid = "105261231072010589964"
sophie.avatar_url = "https://lh3.googleusercontent.com/a/ACg8ocK3txfQtoBQGgNya9nXWxi3_oBev-UqkBIY-i7wKmM1uy1INNM"
sophie.role = Role.find_by(role_name: "Admin")
sophie.save!

# TESTING DIFFERENT ROLES:
# Change the role_name below to test different views
# Options: "Admin", "Member", "Alumni", "Visitor"
# After changing, run: docker exec -w /rails_app <container_name> rails db:seed
zack = User.find_or_initialize_by(email: "zack.wilson@tamu.edu")
zack.first_name = "Zack"
zack.last_name = "Wilson"
zack.uid = "105995677431567072607"
zack.avatar_url = "https://lh3.googleusercontent.com/a/ACg8ocIucQ1zn1HpFGYY1IoMQI1NLfkTcxYRQhkPgLL9pVg0Qgv5wgI"
zack.role = Role.find_by(role_name: "Member")  # Changed to Member to test non-admin view
zack.save!

# Test users for role management testing
puts "Creating test users..."

test_member = User.find_or_initialize_by(email: "test.member@tamu.edu")
test_member.first_name = "Test"
test_member.last_name = "Member"
test_member.uid = "test_member_uid_123"
test_member.avatar_url = "https://via.placeholder.com/150"
test_member.role = Role.find_by(role_name: "Member")
test_member.total_points = 45
test_member.save!

test_alumni = User.find_or_initialize_by(email: "test.alumni@tamu.edu")
test_alumni.first_name = "Test"
test_alumni.last_name = "Alumni"
test_alumni.uid = "test_alumni_uid_456"
test_alumni.avatar_url = "https://via.placeholder.com/150"
test_alumni.role = Role.find_by(role_name: "Alumni")
test_alumni.total_points = 150
test_alumni.save!

test_visitor = User.find_or_initialize_by(email: "test.visitor@tamu.edu")
test_visitor.first_name = "Test"
test_visitor.last_name = "Visitor"
test_visitor.uid = "test_visitor_uid_789"
test_visitor.avatar_url = "https://via.placeholder.com/150"
test_visitor.role = Role.find_by(role_name: "Visitor")
test_visitor.total_points = 0
test_visitor.save!

puts "Created #{User.count} total users!"

puts "Creating events..."

events_data = [
  {
    event_name: "YAF Weekly Social - HAPPENING NOW!",
    event_location: "Memorial Student Center, Room 201",
    event_info: "Join us for our weekly social! Great opportunity to meet fellow members and discuss current events. Snacks provided!",
    event_type: "Social",
    event_start: 30.minutes.ago,
    event_finish: 2.hours.from_now,
    event_points: 10,
    is_public: false
  },
  {
    event_name: "Constitution Day Celebration",
    event_location: "Memorial Student Center",
    event_info: "Celebrate Constitution Day with food, games, and discussions about our founding principles and individual liberty.",
    event_type: "Social",
    event_start: 2.days.from_now.change(hour: 17, min: 0),
    event_finish: 2.days.from_now.change(hour: 20, min: 0),
    event_points: 10,
    is_public: true
  },
  {
    event_name: "Monthly Chapter Meeting",
    event_location: "MSC 2400",
    event_info: "Monthly meeting to discuss upcoming events, activism opportunities, and organizational updates. All members encouraged to attend.",
    event_type: "General meeting",
    event_start: 3.days.from_now.change(hour: 18, min: 0),
    event_finish: 3.days.from_now.change(hour: 19, min: 30),
    event_points: 15,
    is_public: false
  },
  {
    event_name: "The Future of Conservative Policy",
    event_location: "Rudder Auditorium",
    event_info: "Join us for an insightful discussion on the future of conservative principles in American politics and policy-making.",
    event_type: "Speaker Event",
    speaker_name: "Ben Shapiro, Political Commentator and Author",
    event_start: 1.week.from_now.change(hour: 18, min: 30),
    event_finish: 1.week.from_now.change(hour: 20, min: 0),
    event_points: 20,
    is_public: true
  },
  {
    event_name: "Reagan Movie Night",
    event_location: "Commons",
    event_info: "Movie screening of the new Reagan biopic. Popcorn and refreshments provided!",
    event_type: "Social",
    event_start: 5.days.from_now.change(hour: 19, min: 0),
    event_finish: 5.days.from_now.change(hour: 22, min: 0),
    event_points: 10,
    is_public: true
  },
  {
    event_name: "Free Speech on Campus",
    event_location: "Zachry Engineering Center",
    event_info: "A critical discussion on protecting First Amendment rights on college campuses and combating censorship.",
    event_type: "Speaker Event",
    speaker_name: "Greg Lukianoff, President of FIRE",
    event_start: 10.days.from_now.change(hour: 17, min: 0),
    event_finish: 10.days.from_now.change(hour: 19, min: 0),
    event_points: 20,
    is_public: true
  },
  {
    event_name: "Fall Semester Planning Meeting",
    event_location: "Evans Library Conference Room",
    event_info: "Important planning meeting for fall semester events and activism initiatives. Officer attendance required.",
    event_type: "General meeting",
    event_start: 2.weeks.from_now.change(hour: 18, min: 0),
    event_finish: 2.weeks.from_now.change(hour: 19, min: 30),
    event_points: 15,
    is_public: false
  },
  {
    event_name: "Second Amendment BBQ",
    event_location: "Research Park",
    event_info: "BBQ social celebrating our constitutional rights. Food, fellowship, and discussion about protecting the Second Amendment.",
    event_type: "Social",
    event_start: 12.days.from_now.change(hour: 17, min: 30),
    event_finish: 12.days.from_now.change(hour: 20, min: 30),
    event_points: 10,
    is_public: true
  },
  {
    event_name: "Economic Freedom and Free Markets",
    event_location: "Rudder Theatre",
    event_info: "Explore the principles of free market capitalism and economic liberty with one of America's leading economists.",
    event_type: "Speaker Event",
    speaker_name: "Dr. Thomas Sowell, Senior Fellow at Hoover Institution",
    event_start: 3.weeks.from_now.change(hour: 16, min: 0),
    event_finish: 3.weeks.from_now.change(hour: 17, min: 30),
    event_points: 25,
    is_public: true
  }
]

events_data.each do |event_attrs|
  Event.find_or_create_by!(event_name: event_attrs[:event_name]) do |event|
    event.assign_attributes(event_attrs)
  end
end

puts "Seeded #{Event.count} total events!"