FactoryBot.define do
  factory :question_answer do
    association :interview_question
    content { FFaker::Lorem.paragraph }
    score { rand(0..100) }
    feedback { FFaker::Lorem.sentence }
  end
end
