FactoryBot.define do
  factory :practice_session do
    association :interview
    state { 0 }
    score { rand(0..100) }
    prompt_tokens { 0 }
    completion_tokens { 0 }

    trait :ready do
      state { 1 }
    end

    trait :in_progress do
      state { 2 }
    end

    trait :completed do
      state { 3 }
    end
  end
end
