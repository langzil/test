# Visitor Cleanup Job Documentation

## Overview
This feature automatically removes old visitor accounts from the database to prevent it from filling up with accounts from people who just visited the site once.

## What It Does
- **Automatically deletes** visitor accounts that are older than 24 hours
- **Only affects** users with the "Visitor" role
- **Preserves** all other user types (Admin, Member, Officer, Alumni)
- **Runs daily** at 3:00 AM in both development and production environments

## Implementation Details

### Files Created/Modified

1. **Job File**: [app/jobs/cleanup_visitors_job.rb](app/jobs/cleanup_visitors_job.rb)
   - Contains the logic for finding and deleting old visitor accounts
   - Logs all cleanup actions for audit purposes

2. **Scheduled Task Config**: [config/recurring.yml](config/recurring.yml)
   - Configures the job to run daily at 3am
   - Works in both development and production environments

3. **Test File**: [spec/jobs/cleanup_visitors_job_spec.rb](spec/jobs/cleanup_visitors_job_spec.rb)
   - Comprehensive test coverage for all scenarios
   - Tests edge cases like missing roles, mixed user types, etc.

## How to Test

### Manual Testing (in Rails console or Docker)

```ruby
# Enter Rails console
rails console

# Manually trigger the job
CleanupVisitorsJob.perform_now

# Create test visitors to verify cleanup
visitor_role = Role.find_by(role_name: "Visitor")

# Create an old visitor (will be deleted)
old_visitor = User.create!(
  email: 'test.old@example.com',
  first_name: 'Old',
  last_name: 'Visitor',
  uid: 'test_old',
  role: visitor_role
)
old_visitor.update_column(:updated_at, 25.hours.ago)

# Create a recent visitor (will be kept)
recent_visitor = User.create!(
  email: 'test.recent@example.com',
  first_name: 'Recent',
  last_name: 'Visitor',
  uid: 'test_recent',
  role: visitor_role
)

# Run the job
CleanupVisitorsJob.perform_now

# Verify: old_visitor should be deleted, recent_visitor should remain
User.find_by(email: 'test.old@example.com')      # => nil
User.find_by(email: 'test.recent@example.com')   # => exists
```

### Automated Testing

Run the test suite:
```bash
# In Docker environment
rspec spec/jobs/cleanup_visitors_job_spec.rb

# Or run all tests
rspec spec
```

## Production Behavior

- **Schedule**: Runs every day at 3:00 AM server time
- **Logging**: All cleanup actions are logged to Rails.logger
- **Safety**: Cannot delete non-Visitor accounts
- **Graceful**: Handles missing Visitor role without errors

## Example Log Output

```
CleanupVisitorsJob: Deleting 5 visitor account(s) older than 24 hours
CleanupVisitorsJob: Successfully deleted 5 visitor account(s)
```

or

```
CleanupVisitorsJob: No visitor accounts to clean up
```

## Configuration

To change the cleanup schedule or timeframe, edit:

### Schedule (when it runs)
File: [config/recurring.yml](config/recurring.yml)
```yaml
cleanup_visitors:
  class: CleanupVisitorsJob
  queue: default
  schedule: every day at 3am  # Change this line
```

### Timeframe (how old accounts must be)
File: [app/jobs/cleanup_visitors_job.rb](app/jobs/cleanup_visitors_job.rb:12)
```ruby
cutoff_time = 24.hours.ago  # Change 24 to desired hours
```

## FAQ

**Q: Will this delete visitors who just signed in?**
A: No, only visitors whose accounts are 24+ hours old will be deleted.

**Q: What happens to visitor data like event check-ins?**
A: The `destroy_all` method will cascade delete any associated data based on your model associations.

**Q: Can I run this job manually?**
A: Yes, in Rails console: `CleanupVisitorsJob.perform_now`

**Q: What if someone is promoted from Visitor to Member?**
A: They won't be deleted because the job only targets users with the Visitor role.

**Q: How do I disable this in production?**
A: Remove the `cleanup_visitors` block from the `production:` section in [config/recurring.yml](config/recurring.yml)

## Related User Model Code

New users are automatically assigned the Visitor role in [app/models/user.rb:61-70](app/models/user.rb#L61-L70):

```ruby
def self.from_google(email:, first_name:, last_name:, uid:, avatar_url:)
  default_role = Role.find_by(role_name: "Visitor") || Role.first
  user = find_or_initialize_by(email: email)

  user.assign_attributes(
    uid: uid,
    first_name: first_name,
    last_name: last_name,
    avatar_url: avatar_url,
    role: user.role || default_role  # New users get Visitor role
  )

  user.save!
  user
end
```
