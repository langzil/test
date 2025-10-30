namespace :messages do
  desc "Delete messages older than 365 days"
  task cleanup: :environment do
    deleted_count = Message.expired.delete_all
    puts "Deleted #{deleted_count} old messages."
  end
end
