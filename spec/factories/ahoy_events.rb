FactoryBot.define do
  factory :ahoy_event, class: "Ahoy::Event" do
    association :visit, factory: :ahoy_visit

    name       { "Landing Page View" }
    time       { Time.current }
    properties { { "page" => "/" } }
  end
end
