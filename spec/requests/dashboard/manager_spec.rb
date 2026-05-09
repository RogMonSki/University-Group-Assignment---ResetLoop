# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Manager Dashboard' do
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

      before do
        sign_in manager

        create(:charter, created_at: 2.months.ago)
        create(:charter, created_at: 1.month.ago)
        create(:charter, created_at: 1.week.ago)
        create(:charter, created_at: Time.current)
      end

      it 'returns a successful 200 response' do
        get dashboard_manager_path
        expect(response).to have_http_status(:success)
      end

      it 'calculates and displays the correct total charters count' do
        get dashboard_manager_path

        expect(response.body).to include('Total Charters')
        expect(response.body).to include('4')
        expect(response.body).to include('Total charters created to date')
      end

      it 'renders the Chartkick placeholders for the timeframe charts' do
        get dashboard_manager_path

        # Check for the UI elements
        expect(response.body).to include('Charters Created Over Time')
        expect(response.body).to include('Weekly')
        expect(response.body).to include('Monthly')

        expect(response.body).to include('Chartkick')
      end

      it 'shows the charter date filter form' do
        get dashboard_manager_path
        body = response.body

        expect(body).to include('charter_start_date')
        expect(body).to include('charter_end_date')
      end

      context 'when filtering charters by date range' do
          it 'filters charter totals based on selected dates' do
            # Unfiltered: 4 charters from outer before block
            get dashboard_manager_path
            expect(response.body).to include('Total Charters')
            expect(response.body).to include('4')

            # Filtered to last 10 days (includes 1-week-ago charter only)
            get dashboard_manager_path, params: {
              charter_start_date: 10.days.ago.to_date.to_s,
              charter_end_date: 1.day.ago.to_date.to_s
            }

            expect(response).to have_http_status(:success)
            doc = Nokogiri::HTML(response.body)
            total_text = doc.at_css('.card:has(h5:contains("Total Charters")) h2')&.text&.strip
            expect(total_text).to eq('1')
          end

        context 'when charter dates are invalid' do
          it 'falls back to the default range and returns success' do
            get dashboard_manager_path, params: {
              charter_start_date: 'bad-date',
              charter_end_date: 'also-bad'
            }

            expect(response).to have_http_status(:success)
            expect(response.body).to include('Incorrect charter date')
          end
        end

        context 'when charter start date is after end date' do
          it 'normalizes the range' do
            start_date = 2.days.ago.to_date
            end_date = 10.days.ago.to_date

            get dashboard_manager_path, params: {
              charter_start_date: start_date.to_s,
              charter_end_date: end_date.to_s
            }

            doc = Nokogiri::HTML(response.body)
            start_value = doc.at_css('input[name="charter_start_date"]')&.[]('value')
            end_value = doc.at_css('input[name="charter_end_date"]')&.[]('value')

            expect(start_value).to eq(end_date.to_s)
            expect(end_value).to eq(start_date.to_s)
          end
        end
      end

      it 'renders the manager dashboard' do
        get dashboard_manager_path
        expect(response.body).to include('privileged-dashboard')
      end

      it 'contains traffic metrics section' do
        get dashboard_manager_path
        expect(response.body).to include('bi-graph-up')
        expect(response.body).to include('visitsChart')
        expect(response.body).to include('table-responsive')
      end

      it 'contains registration metrics section' do
        get dashboard_manager_path
        expect(response.body).to include('bi-person-plus')
        expect(response.body).to include('interestChart')
      end

      it 'contains engagement metrics section' do
        get dashboard_manager_path
        expect(response.body).to include('bi-hand-index-thumb')
        expect(response.body).to include('bi-stars')
        expect(response.body).to include('bi-share')
        expect(response.body).to include('bi-currency-dollar')
      end

      it 'contains subscription metrics section' do
        get dashboard_manager_path
        expect(response.body).to include('bi-people')
        expect(response.body).to include('User Subscriptions')
      end

      it 'contains check-in metrics section' do
        get dashboard_manager_path
        expect(response.body).to include('bi-clipboard-check')
        expect(response.body).to include('check-in-stats')
        expect(response.body).to include('Total Check-Ins')
        expect(response.body).to include('Check-Ins by Timeframe')
      end

      context 'when viewing Group Metrics' do
        before do
          owner_a = create(:user, :customer)
          owner_b = create(:user, :customer)

          create(:group, owner: owner_a, user_count: 1)
          create(:group, owner: owner_a, user_count: 3)
          create(:group, owner: owner_b, user_count: 7)
          create(:group, owner: owner_b, user_count: 15)
        end

        it 'shows the total groups card', :aggregate_failures do
          get dashboard_manager_path
          body = response.body

          # 4 groups from outer charter creations + 4 created here = 8 total
          # 4 unique owners from charter groups + 2 created here = 6 unique owners
          expect(body).to include('Total Groups')
          expect(body).to include('8')
          expect(body).to include('6 unique owners')
        end

        it 'shows the groups over time section' do
          get dashboard_manager_path
          body = response.body

          expect(body).to include('Groups Created Over Time')
          expect(body).to include('Weekly')
          expect(body).to include('Monthly')
          expect(body).to include('Chartkick')
        end

        it 'shows the groups by size breakdown', :aggregate_failures do
          get dashboard_manager_path
          body = response.body

          expect(body).to include('Groups by Size')
          expect(body).to include('Solo (1 member)')
          expect(body).to include('Small (2–5 members)')
          expect(body).to include('Medium (6–10 members)')
          expect(body).to include('Large (11+ members)')
        end
      end

      context 'when viewing Check-In Statistics' do
        let(:customer) { create(:user, :customer) }
        let(:other_customer) { create(:user, :customer) }

        before do
          create(:check_in, :text, user: customer, created_at: Time.current)
          create(:check_in, :text, user: customer, created_at: Time.current)
          create(:check_in, :video, user: customer, created_at: Time.current)
          create(:check_in, :photo, user: customer, created_at: 2.months.ago)
          create(:check_in, :text, user: other_customer, created_at: Time.current)
        end

        it 'shows total check-in counts by type', :aggregate_failures do
          get dashboard_manager_path
          body = response.body

          expect(body).to include('check-in-stats')
          expect(body).to include('Text')
          expect(body).to include('Video')
          expect(body).to include('Photo')
          expect(body).to include('Voice')
        end

        it 'shows weekly check-in counts' do
          get dashboard_manager_path
          body = response.body

          expect(body).to include('This Week')
          expect(body).to include('check-in-week-row')
        end

        it 'shows monthly check-in counts' do
          get dashboard_manager_path
          body = response.body

          expect(body).to include('This Month')
          expect(body).to include('check-in-month-row')
        end

        it 'shows average check-ins per active user' do
          get dashboard_manager_path
          body = response.body

          expect(body).to include('Average per Active User')
          expect(body).to include('check-ins/user')
        end

        it 'shows average check-ins per day' do
          get dashboard_manager_path
          body = response.body

          expect(body).to include('Average Check-Ins per Day')
        end

        it 'shows check-ins over time chart' do
          get dashboard_manager_path
          body = response.body

          expect(body).to include('Check-Ins Over Time')
          expect(body).to include('Chartkick')
        end

        context 'when filtering by date range' do
          it 'filters check-in totals based on selected dates' do
            # Unfiltered default range (last 30 days): all 5 check-ins are within range
            get dashboard_manager_path
            expect(response.body).to include('check-in-stats')

            # Filtered to today only (excludes 2-months-ago photo check-in)
            get dashboard_manager_path, params: {
              check_in_start_date: Time.zone.today.to_s,
              check_in_end_date: Time.zone.today.to_s
            }

            expect(response).to have_http_status(:success)
            doc = Nokogiri::HTML(response.body)
            # The photo check-in from 2 months ago should have a count of 0 in the range totals
            rows = doc.css('.check-in-type-row')
            photo_row = rows.find { |r| r.text.include?('Photo') }
            expect(photo_row).to be_present
            expect(photo_row.text).to include('0')

            text_row = rows.find { |r| r.text.include?('Text') }
            expect(text_row).to be_present
            expect(text_row.text).to include('3') # 2 from customer + 1 from other_customer
          end

          it 'shows the date filter form' do
            get dashboard_manager_path
            body = response.body

            expect(body).to include('check_in_start_date')
            expect(body).to include('check_in_end_date')
          end

          context 'when dates are invalid' do
            it 'falls back to the default range and returns success' do
              get dashboard_manager_path, params: {
                check_in_start_date: 'not-a-date',
                check_in_end_date: 'also-not-a-date'
              }

              expect(response).to have_http_status(:success)
              expect(response.body).to include('Incorrect check-in date')
            end
          end

          context 'when start date is after end date' do
            it 'normalizes the range' do
              start_date = 2.days.ago.to_date
              end_date = 10.days.ago.to_date

              get dashboard_manager_path, params: {
                check_in_start_date: start_date.to_s,
                check_in_end_date: end_date.to_s
              }

              doc = Nokogiri::HTML(response.body)
              start_value = doc.at_css('input[name="check_in_start_date"]')&.[]('value')
              end_value = doc.at_css('input[name="check_in_end_date"]')&.[]('value')

              expect(start_value).to eq(end_date.to_s)
              expect(end_value).to eq(start_date.to_s)
            end
          end
        end
      end

      context 'when viewing Active Users' do
        let(:active_customer) { create(:user, :customer) }
        let(:inactive_customer) { create(:user, :customer) }
        let(:active_manager) { create(:user, :manager) }

        before do
          create(:check_in, user: active_customer, created_at: 1.hour.ago)
          create(:check_in, user: inactive_customer, created_at: 25.hours.ago)
          create(:check_in, user: active_manager, created_at: 1.hour.ago)
        end

        it 'shows the active users section' do
          get dashboard_manager_path
          expect(response.body).to include('Active Users')
          expect(response.body).to include('active-users-stats')
        end

        it 'counts only customers with a check-in in the last 24 hours' do
          get dashboard_manager_path
          expect(response.body).to include('Active Customers (Last 24 Hours)')
        end

        it 'excludes customers with only old check-ins and managers with recent check-ins' do
          get dashboard_manager_path
          doc = Nokogiri::HTML(response.body)
          count = doc.at_css('[data-testid="active-customers-count"]')&.text&.strip
          expect(count).to eq('1')
        end
      end

      context 'when viewing Landing Geo Analytics' do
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

        it 'shows grouped counts for Landing Page Views', :aggregate_failures do
          get dashboard_manager_path

          expect(response).to have_http_status(:ok)
          body = response.body

          expect(body).to include('table-responsive')

          expect(body).to include('GB')
          expect(body).to include('London')
          expect(body).to include('US')
          expect(body).to include('New York')

          expect(body).to match(/London.*2/m)
          expect(body).to match(/New York.*1/m)
        end
      end

      context 'when viewing Pricing Interests' do
        before do
          Analytics::PricingInterest.delete_all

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

      context 'when viewing Subscription Stats' do
        before do
          pro_user = create(:user)
          pro_user.user_subscriptions.update!(plan_name: :professional, active: true)

          inactive_pro_user = create(:user)
          inactive_pro_user.user_subscriptions.update!(plan_name: :professional, active: false)

          enterprise_user = create(:user)
          enterprise_user.user_subscriptions.update!(plan_name: :enterprise, active: true)

          inactive_enterprise_user = create(:user)
          inactive_enterprise_user.user_subscriptions.update!(plan_name: :enterprise, active: false)

          create(:user) # another free user
        end

        it 'shows subscription counts by plan', :aggregate_failures do
          get dashboard_manager_path
          body = response.body

          expect(body).to include('User Subscriptions')
          expect(body).to match(/FREE.*Free Tier/m)
          expect(body).to match(/PROFESSIONAL.*Professional/m)
          expect(body).to match(/ENTERPRISE.*Enterprise/m)
        end

        it 'shows active and inactive counts for paid plans', :aggregate_failures do
          get dashboard_manager_path
          body = response.body

          # Professional: 2 total, 1 active, 1 inactive -> (1/1)
          expect(body).to match(%r{PROFESSIONAL.*\(1/1\)}m)
          # Enterprise: 2 total, 1 active, 1 inactive -> (1/1)
          expect(body).to match(%r{ENTERPRISE.*\(1/1\)}m)
        end

        it 'does not show active/inactive counts for free tier' do
          get dashboard_manager_path
          body = response.body

          # Extract the free tier row (between FREE badge and the next tier badge)
          free_section = body[/FREE.*?Free Tier.*?(?=PROFESSIONAL)/m]
          expect(free_section).not_to match(%r{\(\d+/\d+\)})
        end

        context 'when filtering by date range' do
          before do
            UserSubscriptions.delete_all
            Core::Group.destroy_all
            User.where.not(id: manager.id).destroy_all

            within_range_active = create(:user)
            within_range_active.user_subscriptions.update!(
              plan_name: :professional,
              active: true,
              started_at: 5.days.ago
            )

            within_range_inactive = create(:user)
            within_range_inactive.user_subscriptions.update!(
              plan_name: :professional,
              active: false,
              started_at: 6.days.ago
            )

            outside_range_active = create(:user)
            outside_range_active.user_subscriptions.update!(
              plan_name: :enterprise,
              active: true,
              started_at: 2.months.ago
            )

            outside_range_inactive = create(:user)
            outside_range_inactive.user_subscriptions.update!(
              plan_name: :enterprise,
              active: false,
              started_at: 3.months.ago
            )
          end

          it 'filters active and inactive counts based on the selected dates' do
            get dashboard_manager_path, params: {
              start_date: 10.days.ago.to_date.to_s,
              end_date: 2.days.ago.to_date.to_s
            }

            doc = Nokogiri::HTML(response.body)
            stats_text = doc.at_css('.subscription-stats').text.squish

            expect(stats_text).to include('PROFESSIONAL Professional 2 (1/1)')
            expect(stats_text).to include('ENTERPRISE Enterprise 0 (0/0)')
          end
        end

        context 'when dates are invalid' do
          it 'falls back to the default range and returns success' do
            get dashboard_manager_path, params: {
              start_date: 'not-a-date',
              end_date: 'also-not-a-date'
            }

            expect(response).to have_http_status(:success)
            expect(response.body).to include('Incorrect date')

            doc = Nokogiri::HTML(response.body)
            start_value = doc.at_css('input[name="start_date"]')&.[]('value')
            end_value = doc.at_css('input[name="end_date"]')&.[]('value')

            expect(start_value).to eq(Time.zone.now.beginning_of_month.to_date.to_s)
            expect(end_value).to eq(Time.zone.now.end_of_month.to_date.to_s)
          end
        end

        context 'when start date is after end date' do
          it 'normalizes the range' do
            start_date = 2.days.ago.to_date
            end_date = 10.days.ago.to_date

            get dashboard_manager_path, params: {
              start_date: start_date.to_s,
              end_date: end_date.to_s
            }

            doc = Nokogiri::HTML(response.body)
            start_value = doc.at_css('input[name="start_date"]')&.[]('value')
            end_value = doc.at_css('input[name="end_date"]')&.[]('value')

            expect(start_value).to eq(end_date.to_s)
            expect(end_value).to eq(start_date.to_s)
          end
        end
      end

      context 'when viewing Registrations by Location' do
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
        expect(response.body).to include('privileged-dashboard')
      end
    end
  end
end
