FactoryBot.define do
  factory :user_stat do
    user { nil }
    total_attendances { 1 }
    total_payments { "9.99" }
    total_donations { "9.99" }
  end
end
