class CleanupVisitorsJob < ApplicationJob
  queue_as :default

  # Delete visitor accounts that haven't been updated in the last 24 hours
  # This prevents the database from filling up with accounts of people who
  # just visited the site once to check it out
  def perform
    visitor_role = Role.find_by(role_name: "Visitor")
    return unless visitor_role

    # Find visitors whose accounts are at least 24 hours old
    cutoff_time = 24.hours.ago
    visitors_to_delete = User.where(role: visitor_role)
                             .where("updated_at < ?", cutoff_time)

    deleted_count = visitors_to_delete.count

    if deleted_count > 0
      Rails.logger.info "CleanupVisitorsJob: Deleting #{deleted_count} visitor account(s) older than 24 hours"
      visitors_to_delete.destroy_all
      Rails.logger.info "CleanupVisitorsJob: Successfully deleted #{deleted_count} visitor account(s)"
    else
      Rails.logger.info "CleanupVisitorsJob: No visitor accounts to clean up"
    end
  end
end
