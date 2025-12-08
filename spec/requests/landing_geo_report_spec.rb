require "rails_helper"

RSpec.describe "Landing geo report", type: :request do
  let(:manager) { create(:user, :manager) }

  describe "GET /reports/landing_geo" do
    before do
      login_as(manager, scope: :user)

      2.times do
        visit = create(:ahoy_visit,
                       country: "GB",
                       region:  "England",
                       city:    "London")
        create(:ahoy_event,
               visit: visit,
               name:  "Landing Page View")
      end

      ny_visit = create(:ahoy_visit,
                        country: "US",
                        region:  "New York",
                        city:    "New York")
      create(:ahoy_event, visit: ny_visit, name: "Landing Page View")

      other_visit = create(:ahoy_visit,
                           country: "GB",
                           region:  "England",
                           city:    "London")
      create(:ahoy_event, visit: other_visit, name: "Some Other Event")
    end

    it "returns success" do
      get landing_geo_report_path
      expect(response).to have_http_status(:ok)
    end

    it "shows grouped counts by country/region/city" do
      get landing_geo_report_path

      expect(response.body).to include("GB")
      expect(response.body).to include("England")
      expect(response.body).to include("London")
      expect(response.body).to include("US")
      expect(response.body).to include("New York")

      expect(response.body.scan(">2<").length).to be >= 1
      expect(response.body.scan(">1<").length).to be >= 1
    end
  end
end
