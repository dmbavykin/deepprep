FactoryBot.define do
  factory :question_answer do
    association :interview_question
    content { FFaker::Lorem.paragraph }
    feedback { FFaker::Lorem.sentence }

    trait :with_score do
      score { rand(0..100) }
    end
  end
end
