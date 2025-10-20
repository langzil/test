# db/seeds.rb

puts "Seeding ..."

# ---------- Roles ----------
roles = %w[Member Admin Officer]
roles.each { |name| Role.find_or_create_by!(role_name: name) }

# ---------- Users ----------
users_data = [
  { email: "smlamothe@tamu.edu", first_name: "Sophie", last_name: "Lamothe", role_name: "Member" },
  { email: "jane.doe@tamu.edu",  first_name: "Jane",   last_name: "Doe",     role_name: "Member" },
  { email: "john.smith@tamu.edu", first_name: "John",   last_name: "Smith",   role_name: "Member" },
  { email: "maria.garcia@tamu.edu", first_name: "Maria", last_name: "Garcia", role_name: "Officer" },
  { email: "zack.wilson@tamu.edu", first_name: "Zack",  last_name: "Wilson",  role_name: "Member" }
]

USERS = users_data.map do |u|
  role = Role.find_by!(role_name: u.delete(:role_name))
  User.find_or_create_by!(email: u[:email]) do |user|
    user.first_name = u[:first_name]
    user.last_name  = u[:last_name]
    user.role       = role
    # set Devise-required fields if needed in your app:
    user.password = SecureRandom.hex(8) if user.respond_to?(:password=) && user.encrypted_password.blank?
  end
end
puts "Users: #{User.count}"

# ---------- Events ----------
# Adjust event_type values if you use an enum; otherwise strings are fine.
now = Time.current
events_data = [
  { event_name: "Constitution Day Celebration", event_location: "Memorial Student Center",
    event_info: "Celebrate Constitution Day with food, games, and discussions.",
    event_type: "Social", event_start: now + 2.days, event_finish: now + 2.days + 3.hours,
    event_points: 10, is_public: true },

  { event_name: "Monthly Chapter Meeting", event_location: "MSC 2400",
    event_info: "Organizational updates and upcoming events.",
    event_type: "General meeting", event_start: now + 3.days, event_finish: now + 3.days + 90.minutes,
    event_points: 15, is_public: false },

  { event_name: "The Future of Conservative Policy", event_location: "Rudder Auditorium",
    event_info: "Discussion on conservative principles in policy-making.",
    event_type: "Speaker Event", speaker_name: "Ben Shapiro",
    event_start: now + 1.week, event_finish: now + 1.week + 90.minutes,
    event_points: 20, is_public: true },

  { event_name: "Reagan Movie Night", event_location: "Commons",
    event_info: "Movie screening with popcorn and refreshments.",
    event_type: "Social", event_start: now + 5.days, event_finish: now + 5.days + 3.hours,
    event_points: 10, is_public: true },

  { event_name: "Free Speech on Campus", event_location: "Zachry Engineering Center",
    event_info: "Protecting First Amendment rights on campus.",
    event_type: "Speaker Event", speaker_name: "Greg Lukianoff",
    event_start: now + 10.days, event_finish: now + 10.days + 2.hours,
    event_points: 20, is_public: true }
]

EVENTS = events_data.map { |attrs| Event.find_or_create_by!(event_name: attrs[:event_name]) { |e| e.assign_attributes(attrs) } }
puts "Events: #{Event.count}"

# ---------- Attendances (checked-ins) ----------
# Helper to "check in" a user to an event
def check_in(user, event, at: Time.current - rand(1..72).hours)
  Attendance.find_or_create_by!(user_id: user.id, event_id: event.id) do |a|
    a.checked_in_at = at
  end
end

sophie = User.find_by!(email: "smlamothe@tamu.edu")
jane   = User.find_by!(email: "jane.doe@tamu.edu")
john   = User.find_by!(email: "john.smith@tamu.edu")
maria  = User.find_by!(email: "maria.garcia@tamu.edu")
zack   = User.find_by!(email: "zack.wilson@tamu.edu")

con_day  = Event.find_by!(event_name: "Constitution Day Celebration")
meeting  = Event.find_by!(event_name: "Monthly Chapter Meeting")
policy   = Event.find_by!(event_name: "The Future of Conservative Policy")
reagan   = Event.find_by!(event_name: "Reagan Movie Night")
speech   = Event.find_by!(event_name: "Free Speech on Campus")

# Sample check-ins
check_in(sophie, con_day)
check_in(sophie, meeting)
check_in(sophie, policy)

check_in(jane, con_day)
check_in(jane, reagan)

check_in(john, meeting)
check_in(john, speech)

check_in(maria, policy)
check_in(maria, reagan)
check_in(maria, speech)

check_in(zack, con_day)

puts "Attendances: #{Attendance.count}"

puts "Done."
