require "rails_helper"

RSpec.feature "Landing geo report", type: :feature do
  let(:manager) { create(:user, :manager) }

  scenario "user visits landing page then views the geo report" do
    login_as(manager, scope: :user)

    2.times { visit root_path }

    visit landing_geo_report_path

    expect(page).to have_content("Landing page visits by geographic location")
    expect(page).to have_content("Visits")
  end
end
