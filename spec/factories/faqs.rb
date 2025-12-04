FactoryBot.define do
  factory :faq do
    email { "test@example.com" }
    question { "Sample question?" }
    answer { "" }
    visible { false }
    clicks { 0 }
  end
end