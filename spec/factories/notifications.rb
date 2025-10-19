FactoryBot.define do
  factory :notification do
    notification_title { "MyString" }
    notification_content { "MyText" }
    role { nil }
  end
end
