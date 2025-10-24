FactoryBot.define do
  factory :interview do
    association :user, :confirmed
    company_url { FFaker::Internet.uri("https") }
    role { FFaker::Job.title }
    job_description { FFaker::Lorem.paragraph }
  end
end
