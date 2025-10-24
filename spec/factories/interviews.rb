FactoryBot.define do
  factory :interview do
    association :user
    company_url { FFaker::Internet.http_url }
    role { FFaker::Job.title }
    job_description { FFaker::Lorem.paragraph }
  end
end
