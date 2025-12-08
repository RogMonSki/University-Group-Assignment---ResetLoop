FactoryBot.define do
  factory :ahoy_visit, class: "Ahoy::Visit" do
    visit_token   { SecureRandom.hex(16) }
    visitor_token { SecureRandom.hex(16) }
    started_at    { Time.current }

    country  { "GB" }
    region   { "England" }
    city     { "London" }
    ip       { "1.2.3.4" }
  end
end
