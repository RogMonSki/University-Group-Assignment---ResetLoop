require "rails_helper"

RSpec.describe "Registration reports", type: :request do
  let(:manager) { create(:user, :manager) }

  describe "GET /reports/registrations_by_location" do
    let!(:visit_ny) { create(:ahoy_visit, country: "US", city: "New York") }
    let!(:visit_la) { create(:ahoy_visit, country: "US", city: "Los Angeles") }
    let!(:visit_london) { create(:ahoy_visit, country: "UK", city: "London") }
    let!(:visit_paris)  { create(:ahoy_visit, country: "FR", city: "Paris") }
    
    before do
      login_as(manager, scope: :user)
      create_list(:user, 2, ahoy_visit: visit_ny)
      create_list(:user, 1, ahoy_visit: visit_la)
      create_list(:user, 3, ahoy_visit: visit_london)
      create_list(:user, 1, ahoy_visit: visit_paris)
    end

    it "returns 200 OK" do
      get registrations_by_location_report_path
      expect(response).to have_http_status(:ok)
    end

    it "renders grouped registration counts by country and city" do
      get registrations_by_location_report_path
      body = response.body

      expect(body).to include("User Registrations by Location")

      expect(body).to include("US")
      expect(body).to include("New York")
      expect(body).to include("Los Angeles")


      expect(body).to include("UK")
      expect(body).to include("London")
      expect(body).to include("3")

      expect(body).to include("FR")
      expect(body).to include("Paris")
      expect(body).to include("1")

      expect(response.body.scan(">1<").length).to be >= 1
      expect(response.body.scan(">2<").length).to be >= 1
      expect(response.body.scan(">3<").length).to be >= 1
      expect(response.body.scan(">4<").length).to be >= 1
    end
  end
end
