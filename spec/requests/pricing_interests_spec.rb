require "rails_helper"

RSpec.describe "PricingInterests", type: :request do
  describe "POST /pricing_interest/:plan (track)" do
    it "creates a pricing interest and redirects for a valid plan" do
      expect {
        post pricing_interest_path("free")
      }.to change(PricingInterest, :count).by(1)

      expect(response).to redirect_to(root_path(anchor: "pricing"))

      interest = PricingInterest.last
      expect(interest.plan).to eq("free")
    end

    it "stores ip_address and user_agent" do
      headers = { "HTTP_USER_AGENT" => "RSpec Browser" }

      post pricing_interest_path("professional"), headers: headers

      interest = PricingInterest.last
      expect(interest.user_agent).to eq("RSpec Browser")
      expect(interest.ip_address).to be_present
    end

    it "does NOT create a record for an unknown plan but still redirects" do
      expect {
        post pricing_interest_path("gold")
      }.not_to change(PricingInterest, :count)

      expect(response).to redirect_to(root_path(anchor: "pricing"))
    end
  end

  describe "GET /pricing_interest_report (report)" do
    let(:admin) { create(:user, :admin) }

    before do
      login_as(admin, scope: :user)
    
      PricingInterest.delete_all

      @date1 = Date.new(2024, 1, 1)
      @date2 = Date.new(2024, 1, 2)

      create(:pricing_interest,
             plan: "free",
             created_at: @date1.beginning_of_day,
             updated_at: @date1.beginning_of_day)

      create(:pricing_interest,
             plan: "free",
             created_at: @date1.change(hour: 12),
             updated_at: @date1.change(hour: 12))

      create(:pricing_interest,
             plan: "professional",
             created_at: @date2.change(hour: 9),
             updated_at: @date2.change(hour: 9))
    end

    it "responds successfully" do
      get pricing_interest_report_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Pricing Interest Report")
    end

    it "shows total clicks per plan in the HTML" do
      get pricing_interest_report_path

      expect(response.body).to match(/Free.*2/m)
      expect(response.body).to match(/Professional.*1/m)

      expect(response.body).to match(/Enterprise.*0/m)
    end

    it "shows per-day counts in the HTML" do
      get pricing_interest_report_path

      expect(response.body).to match(/2024-01-01.*Free.*2/m)
      expect(response.body).to match(/2024-01-02.*Professional.*1/m)
    end
  end
end
