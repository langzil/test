# db/seeds.rb
puts "Seeding ..."

# ---------- Roles ----------
# Union of both sets (your roles + incoming roles)
%w[Admin Member Alumni Visitor].each do |name|
  Role.find_or_create_by!(role_name: name)
end

# ---------- Helpers ----------
def set_optional_user_fields!(user, uid: nil, avatar_url: nil, total_points: nil)
  user.uid         = uid if uid && user.respond_to?(:uid=)
  user.avatar_url  = avatar_url if avatar_url && user.respond_to?(:avatar_url=)
  user.total_points = total_points if !total_points.nil? && user.respond_to?(:total_points=)

  # For Devise confirmable apps
  user.confirmed_at = Time.current if user.respond_to?(:confirmed_at) && user.confirmed_at.nil?

  # For database_authenticatable apps (some projects won't have password)
  if user.respond_to?(:password=) && user.respond_to?(:encrypted_password) && user.encrypted_password.blank?
    user.password = SecureRandom.hex(8)
  end
end

def upsert_user!(email:, first_name:, last_name:, role_name:, uid: nil, avatar_url: nil, total_points: nil)
  role = Role.find_by!(role_name: role_name)
  user = User.find_or_initialize_by(email: email)
  user.first_name = first_name
  user.last_name  = last_name
  user.role       = role
  set_optional_user_fields!(user, uid: uid, avatar_url: avatar_url, total_points: total_points)
  user.save!
  user
end

def upsert_event!(attrs)
  Event.find_or_create_by!(event_name: attrs[:event_name]) do |e|
    e.assign_attributes(attrs.except(:event_name))
  end
end

def check_in(user, event, at: Time.current - rand(1..72).hours)
  Attendance.find_or_create_by!(user_id: user.id, event_id: event.id) do |a|
    a.checked_in_at = at
  end
end

# ---------- Users ----------
# Your core users (for leaderboard testing)
core_users = [
  { email: "smlamothe@tamu.edu", first_name: "Sophie", last_name: "Lamothe", role_name: "Admin" },
  { email: "jane.doe@tamu.edu",  first_name: "Jane",   last_name: "Doe",     role_name: "Member" },
  { email: "john.smith@tamu.edu", first_name: "John",   last_name: "Smith",   role_name: "Member" },
  { email: "maria.garcia@tamu.edu", first_name: "Maria", last_name: "Garcia", role_name: "Member" },
  { email: "zack.wilson@tamu.edu", first_name: "Zack",  last_name: "Wilson",  role_name: "Admin" }, # you can switch to Member to test non-admin
  { email: "zian.liang@tamu.edu", first_name: "Zian",  last_name: "Liang",  role_name: "Admin" }
]

# Incoming "role management test users" (OAuth-friendly)
role_test_users = [
  {
    email: "test.member@tamu.edu",
    first_name: "Test", last_name: "Member", role_name: "Member",
    uid: "test_member_uid_123", avatar_url: "https://via.placeholder.com/150", total_points: 45
  },
  {
    email: "test.alumni@tamu.edu",
    first_name: "Test", last_name: "Alumni", role_name: "Alumni",
    uid: "test_alumni_uid_456", avatar_url: "https://via.placeholder.com/150", total_points: 150
  },
  {
    email: "test.visitor@tamu.edu",
    first_name: "Test", last_name: "Visitor", role_name: "Visitor",
    uid: "test_visitor_uid_789", avatar_url: "https://via.placeholder.com/150", total_points: 0
  }
]

# Additional users for pagination testing (25+ total users)
additional_users = [
  { email: "alex.johnson@tamu.edu", first_name: "Alex", last_name: "Johnson", role_name: "Member" },
  { email: "emily.brown@tamu.edu", first_name: "Emily", last_name: "Brown", role_name: "Member" },
  { email: "michael.davis@tamu.edu", first_name: "Michael", last_name: "Davis", role_name: "Member" },
  { email: "sarah.miller@tamu.edu", first_name: "Sarah", last_name: "Miller", role_name: "Member" },
  { email: "david.wilson@tamu.edu", first_name: "David", last_name: "Wilson", role_name: "Member" },
  { email: "jessica.moore@tamu.edu", first_name: "Jessica", last_name: "Moore", role_name: "Member" },
  { email: "james.taylor@tamu.edu", first_name: "James", last_name: "Taylor", role_name: "Alumni" },
  { email: "jennifer.anderson@tamu.edu", first_name: "Jennifer", last_name: "Anderson", role_name: "Member" },
  { email: "robert.thomas@tamu.edu", first_name: "Robert", last_name: "Thomas", role_name: "Member" },
  { email: "linda.jackson@tamu.edu", first_name: "Linda", last_name: "Jackson", role_name: "Member" },
  { email: "william.white@tamu.edu", first_name: "William", last_name: "White", role_name: "Member" },
  { email: "elizabeth.harris@tamu.edu", first_name: "Elizabeth", last_name: "Harris", role_name: "Member" },
  { email: "charles.martin@tamu.edu", first_name: "Charles", last_name: "Martin", role_name: "Member" },
  { email: "barbara.thompson@tamu.edu", first_name: "Barbara", last_name: "Thompson", role_name: "Alumni" },
  { email: "daniel.garcia@tamu.edu", first_name: "Daniel", last_name: "Garcia", role_name: "Member" },
  { email: "nancy.martinez@tamu.edu", first_name: "Nancy", last_name: "Martinez", role_name: "Member" },
  { email: "paul.robinson@tamu.edu", first_name: "Paul", last_name: "Robinson", role_name: "Member" },
  { email: "karen.clark@tamu.edu", first_name: "Karen", last_name: "Clark", role_name: "Member" },
  { email: "mark.rodriguez@tamu.edu", first_name: "Mark", last_name: "Rodriguez", role_name: "Member" },
  { email: "betty.lewis@tamu.edu", first_name: "Betty", last_name: "Lewis", role_name: "Member" },
  { email: "george.lee@tamu.edu", first_name: "George", last_name: "Lee", role_name: "Member" },
  { email: "helen.walker@tamu.edu", first_name: "Helen", last_name: "Walker", role_name: "Alumni" },
  { email: "steven.hall@tamu.edu", first_name: "Steven", last_name: "Hall", role_name: "Member" },
  { email: "dorothy.allen@tamu.edu", first_name: "Dorothy", last_name: "Allen", role_name: "Member" },
  { email: "kenneth.young@tamu.edu", first_name: "Kenneth", last_name: "Young", role_name: "Member" },
  { email: "lisa.hernandez@tamu.edu", first_name: "Lisa", last_name: "Hernandez", role_name: "Member" },
  { email: "brian.king@tamu.edu", first_name: "Brian", last_name: "King", role_name: "Visitor" },
  { email: "sandra.wright@tamu.edu", first_name: "Sandra", last_name: "Wright", role_name: "Member" },
  { email: "anthony.lopez@tamu.edu", first_name: "Anthony", last_name: "Lopez", role_name: "Member" },
  { email: "ashley.hill@tamu.edu", first_name: "Ashley", last_name: "Hill", role_name: "Member" }
]

# Upsert all users (no duplicates; idempotent)
(core_users + role_test_users + additional_users).each { |attrs| upsert_user!(**attrs) }
puts "Users: #{User.count}"

# Convenience references
sophie = User.find_by(email: "smlamothe@tamu.edu")
jane   = User.find_by(email: "jane.doe@tamu.edu")
john   = User.find_by(email: "john.smith@tamu.edu")
maria  = User.find_by(email: "maria.garcia@tamu.edu")
zack   = User.find_by(email: "zack.wilson@tamu.edu")

# ---------- Events ----------
# Merge both event lists (kept unique by event_name)
now = Time.current
events_data = [
  # Your shorter list
  {
    event_name: "Constitution Day Celebration",
    event_location: "Memorial Student Center",
    event_info: "Celebrate Constitution Day with food, games, and discussions.",
    event_type: "Social",
    event_start: now + 2.days,
    event_finish: now + 2.days + 3.hours,
    event_points: 10,
    is_public: true
  },
  {
    event_name: "Monthly Chapter Meeting",
    event_location: "MSC 2400",
    event_info: "Organizational updates and upcoming events.",
    event_type: "General meeting",
    event_start: now + 3.days,
    event_finish: now + 3.days + 90.minutes,
    event_points: 15,
    is_public: false
  },
  {
    event_name: "The Future of Conservative Policy",
    event_location: "Rudder Auditorium",
    event_info: "Discussion on conservative principles in policy-making.",
    event_type: "Speaker Event",
    speaker_name: "Ben Shapiro",
    event_start: now + 1.week,
    event_finish: now + 1.week + 90.minutes,
    event_points: 20,
    is_public: true
  },
  {
    event_name: "Reagan Movie Night",
    event_location: "Commons",
    event_info: "Movie screening with popcorn and refreshments.",
    event_type: "Social",
    event_start: now + 5.days,
    event_finish: now + 5.days + 3.hours,
    event_points: 10,
    is_public: true
  },
  {
    event_name: "Free Speech on Campus",
    event_location: "Zachry Engineering Center",
    event_info: "Protecting First Amendment rights on campus.",
    event_type: "Speaker Event",
    speaker_name: "Greg Lukianoff",
    event_start: now + 10.days,
    event_finish: now + 10.days + 2.hours,
    event_points: 20,
    is_public: true
  },

  # Incoming longer list (kept only unique names; duplicates above are already covered)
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

events = events_data.uniq { |e| e[:event_name] }.map { |attrs| upsert_event!(attrs) }
puts "Events: #{Event.count}"

# Quick lookup by name
find_event = ->(name) { Event.find_by(event_name: name) }
con_day  = find_event.call("Constitution Day Celebration")
meeting  = find_event.call("Monthly Chapter Meeting")
policy   = find_event.call("The Future of Conservative Policy")
reagan   = find_event.call("Reagan Movie Night")
speech   = find_event.call("Free Speech on Campus")

# ---------- Attendances (sample check-ins for leaderboard) ----------
# Get all users for random check-ins
all_users = User.all.to_a
all_events = Event.all.to_a

# Core users get guaranteed check-ins
[sophie, jane, john, maria, zack].compact!
if sophie && con_day then check_in(sophie, con_day) end
if sophie && meeting then check_in(sophie, meeting) end
if sophie && policy  then check_in(sophie, policy)  end

if jane && con_day   then check_in(jane, con_day)   end
if jane && reagan    then check_in(jane, reagan)    end

if john && meeting   then check_in(john, meeting)   end
if john && speech    then check_in(john, speech)    end

if maria && policy   then check_in(maria, policy)   end
if maria && reagan   then check_in(maria, reagan)   end
if maria && speech   then check_in(maria, speech)   end

if zack && con_day   then check_in(zack, con_day)   end

# Random check-ins for other users to generate varied point totals
all_users.each do |user|
  # Skip if already checked in above
  next if [sophie, jane, john, maria, zack].include?(user)
  
  # Randomly attend 0-5 events
  num_events = rand(0..5)
  all_events.sample(num_events).each do |event|
    check_in(user, event)
  end
end

puts "Attendances: #{Attendance.count}"

# ---------- Preset Chatrooms ----------
puts "Creating preset chatrooms..."

# Get all roles
admin_role = Role.find_by(role_name: "Admin")
member_role = Role.find_by(role_name: "Member")
alumni_role = Role.find_by(role_name: "Alumni")
visitor_role = Role.find_by(role_name: "Visitor")

# General chatroom - accessible to all roles
general = Chatroom.find_or_create_by!(chatroom_name: "general")
[admin_role, member_role, alumni_role, visitor_role].compact.each do |role|
  ChatroomMembership.find_or_create_by!(chatroom: general, role: role)
end

# Announcements chatroom - all roles can see, only admins can post
announcements = Chatroom.find_or_create_by!(chatroom_name: "announcements")
[admin_role, member_role, alumni_role, visitor_role].compact.each do |role|
  ChatroomMembership.find_or_create_by!(chatroom: announcements, role: role)
end

# Alumni chatroom - only alumni and admin can access
alumni_chat = Chatroom.find_or_create_by!(chatroom_name: "alumni")
[admin_role, alumni_role].compact.each do |role|
  ChatroomMembership.find_or_create_by!(chatroom: alumni_chat, role: role)
end

puts "Chatrooms: #{Chatroom.count}"

puts "Done."
