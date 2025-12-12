# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Manager Dashboard', type: :request do
  include Devise::Test::IntegrationHelpers

  describe 'GET /dashboard/manager' do
    context 'when not logged in' do
      it 'redirects to login page' do
        get dashboard_manager_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'denies access' do
        get dashboard_manager_path
        expect(response).to redirect_to(root_path)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'returns a successful response' do
        get dashboard_manager_path
        expect(response).to have_http_status(:success)
      end

      it 'renders the manager dashboard' do
        get dashboard_manager_path
        expect(response.body).to include('Manager Dashboard')
      end

      it 'contains traffic metrics section' do
        get dashboard_manager_path
        expect(response.body).to include('Traffic Metrics')
        expect(response.body).to include('Page Visits Over Time')
        expect(response.body).to include('Page Visits by Location')
      end

      it 'contains registration metrics section' do
        get dashboard_manager_path
        expect(response.body).to include('Registration Metrics')
        expect(response.body).to include('Registrations Over Time')
        expect(response.body).to include('Registrations by Location')
      end

      it 'contains engagement metrics section' do
        get dashboard_manager_path
        expect(response.body).to include('Engagement Metrics')
        expect(response.body).to include('Feature Interests')
        expect(response.body).to include('Feature Shares')
        expect(response.body).to include('Pricing Interest')
      end
      context 'Landing Geo Analytics' do
        before do
          2.times do
            visit = create(:ahoy_visit, country: 'GB', region: 'England', city: 'London')
            create(:ahoy_event, visit: visit, name: 'Landing Page View')
          end

          ny_visit = create(:ahoy_visit, country: 'US', region: 'New York', city: 'New York')
          create(:ahoy_event, visit: ny_visit, name: 'Landing Page View')

          other_visit = create(:ahoy_visit, country: 'GB', region: 'England', city: 'London')
          create(:ahoy_event, visit: other_visit, name: 'Some Other Event')
        end

        it 'shows grouped counts for Landing Page Views' do
          get dashboard_manager_path

          expect(response).to have_http_status(:ok)
          body = response.body

          expect(body).to include('Landing Page Visits by Location')

          expect(body).to include('GB')
          expect(body).to include('London')
          expect(body).to include('US')
          expect(body).to include('New York')

          expect(body).to match(/London.*2/m)
          expect(body).to match(/New York.*1/m)
        end
      end

      context 'Pricing Interests' do
        before do
          PricingInterest.delete_all

          today = Time.current
          yesterday = 1.day.ago

          create(:pricing_interest, plan: 'free', created_at: today)
          create(:pricing_interest, plan: 'free', created_at: today)

          create(:pricing_interest, plan: 'professional', created_at: yesterday)
        end

        it "shows pricing interest summary and 'Today' metrics" do
          get dashboard_manager_path
          body = response.body

          expect(body).to include('Pricing Interest')

          expect(body).to match(/Free Tier.*2/m)
          expect(body).to match(/Professional.*1/m)

          expect(body).to include('+2')
        end
      end

      context 'Registrations by Location' do
        let!(:visit_ny)     { create(:ahoy_visit, country: 'US', city: 'New York') }
        let!(:visit_london) { create(:ahoy_visit, country: 'UK', city: 'London') }
        let!(:visit_paris)  { create(:ahoy_visit, country: 'FR', city: 'Paris') }

        before do
          create_list(:user, 2, ahoy_visit: visit_ny)      # 2 Users from NY
          create_list(:user, 3, ahoy_visit: visit_london)  # 3 Users from London
          create_list(:user, 1, ahoy_visit: visit_paris)   # 1 User from Paris
        end

        it 'shows registration counts by location' do
          get dashboard_manager_path
          body = response.body

          expect(body).to include('Registrations by Location')

          expect(body).to match(/New York.*2/m)
          expect(body).to match(/London.*3/m)
          expect(body).to match(/Paris.*1/m)
        end
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'returns a successful response' do
        get dashboard_manager_path
        expect(response).to have_http_status(:success)
      end

      it 'renders the manager dashboard' do
        get dashboard_manager_path
        expect(response.body).to include('Manager Dashboard')
      end
    end
  end
end
