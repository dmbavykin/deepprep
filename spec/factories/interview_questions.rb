FactoryBot.define do
  factory :interview_question do
    association :practice_session
    category { %w[Behavioral Technical SystemDesign].sample }
    difficulty { %w[Easy Medium Hard].sample }
    topic { FFaker::Skill.specialty }
    question { FFaker::Lorem.sentence }
    rationale { FFaker::Lorem.paragraph }
    state { 0 }

    trait :answered do
      state { 1 }
    end

    trait :scoring do
      state { 2 }
    end

    trait :scored do
      state { 3 }
    end
  end
end
