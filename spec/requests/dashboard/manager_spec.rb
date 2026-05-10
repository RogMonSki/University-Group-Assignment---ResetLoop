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

      before { sign_in manager }

      it 'returns a successful 200 response' do
        get dashboard_manager_path
        expect(response).to have_http_status(:success)
      end

      it 'renders the manager dashboard' do
        get dashboard_manager_path
        expect(response).to have_http_status(:success)
        expect(response.body).to include('data-testid="privileged-dashboard"')
      end

      it 'does not show navigation buttons' do
        get dashboard_manager_path
        doc = Nokogiri::HTML(response.body)
        nav_links = doc.css('.nav a').map(&:text)
        expect(nav_links).not_to include('Admin Dashboard')
        expect(nav_links).not_to include('Manager Dashboard')
      end

      it 'renders expected dashboard sections' do
        get dashboard_manager_path
        %w[traffic registrations subscriptions engagement groups check_ins charters].each do |section|
          expect(response.body).to include("id=\"#{section}\"")
        end
      end

      context 'when filtering charters by date range' do
        before do
          create(:charter, created_at: 2.months.ago)
          create(:charter, created_at: 1.month.ago)
          create(:charter, created_at: 1.week.ago)
          create(:charter, created_at: Time.current)
        end

        it 'filters charter totals based on selected dates' do
          get dashboard_manager_path
          doc = Nokogiri::HTML(response.body)
          total = doc.at_css('[data-testid="total-charters-count"]')&.text&.strip
          expect(total).to eq('4')

          get dashboard_manager_path, params: {
            charter_start_date: 10.days.ago.to_date.to_s,
            charter_end_date: 1.day.ago.to_date.to_s
          }

          expect(response).to have_http_status(:success)
          doc = Nokogiri::HTML(response.body)
          total_text = doc.at_css('[data-testid="total-charters-count"]')&.text&.strip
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

      context 'when viewing Charter Metrics' do
        before do
          Charter.destroy_all
          create(:charter, reset: false, created_at: 3.days.ago)
          create(:charter, reset: true, created_at: 2.days.ago)
          create(:charter, reset: true, created_at: 1.day.ago)
        end

        it 'shows correct counts for all charter types', :aggregate_failures do
          get dashboard_manager_path
          doc = Nokogiri::HTML(response.body)

          total = doc.at_css('[data-testid="total-charters-count"]')&.text&.strip
          expect(total).to eq('3')

          reset_total = doc.at_css('[data-testid="total-reset-charters-count"]')&.text&.strip
          expect(reset_total).to eq('2')

          standard_total = doc.at_css('[data-testid="total-standard-charters-count"]')&.text&.strip
          expect(standard_total).to eq('1')

          incomplete = doc.at_css('[data-testid="incomplete-reset-charters-count"]')&.text&.strip
          expect(incomplete).to eq('2')

          completed = doc.at_css('[data-testid="completed-reset-charters-count"]')&.text&.strip
          expect(completed).to eq('0')
        end

        it 'renders chart over time tabs for all charter types', :aggregate_failures do
          get dashboard_manager_path

          expect(response.body).to include('data-testid="charter-time-tabs"')
          expect(response.body).to include('data-testid="reset-charter-time-tabs"')
          expect(response.body).to include('data-testid="standard-charter-time-tabs"')
        end

        it 'filters all charter types by date range', :aggregate_failures do
          create(:charter, reset: false, created_at: 30.days.ago)

          get dashboard_manager_path, params: {
            charter_start_date: 7.days.ago.to_date.to_s,
            charter_end_date: Time.zone.today.to_s
          }

          doc = Nokogiri::HTML(response.body)
          expect(doc.at_css('[data-testid="total-charters-count"]')&.text&.strip).to eq('3')
          expect(doc.at_css('[data-testid="total-reset-charters-count"]')&.text&.strip).to eq('2')
          expect(doc.at_css('[data-testid="total-standard-charters-count"]')&.text&.strip).to eq('1')
        end

        it 'filters completion stats by date range', :aggregate_failures do
          create(:charter, reset: false, created_at: 30.days.ago)

          get dashboard_manager_path, params: {
            charter_start_date: 7.days.ago.to_date.to_s,
            charter_end_date: Time.zone.today.to_s
          }

          doc = Nokogiri::HTML(response.body)
          expect(doc.at_css('[data-testid="incomplete-reset-charters-count"]')&.text&.strip).to eq('2')
          expect(doc.at_css('[data-testid="completed-reset-charters-count"]')&.text&.strip).to eq('0')
        end

        it 'shows zero counts when no charters exist' do
          Charter.destroy_all

          get dashboard_manager_path
          doc = Nokogiri::HTML(response.body)

          expect(doc.at_css('[data-testid="total-charters-count"]')&.text&.strip).to eq('0')
          expect(doc.at_css('[data-testid="total-reset-charters-count"]')&.text&.strip).to eq('0')
          expect(doc.at_css('[data-testid="total-standard-charters-count"]')&.text&.strip).to eq('0')
          expect(doc.at_css('[data-testid="incomplete-reset-charters-count"]')&.text&.strip).to eq('0')
          expect(doc.at_css('[data-testid="completed-reset-charters-count"]')&.text&.strip).to eq('0')
        end

        it 'shows correct incomplete and completed reset charter counts' do
          Charter.destroy_all
          create(:charter, reset: true, completed_at: nil, created_at: 5.days.ago)
          create(:charter, reset: true, completed_at: nil, created_at: 3.days.ago)
          create(:charter, reset: true, completed_at: 1.day.ago, created_at: 4.days.ago)

          get dashboard_manager_path
          doc = Nokogiri::HTML(response.body)

          incomplete = doc.at_css('[data-testid="incomplete-reset-charters-count"]')&.text&.strip
          expect(incomplete).to eq('2')

          completed = doc.at_css('[data-testid="completed-reset-charters-count"]')&.text&.strip
          expect(completed).to eq('1')

          reset_total = doc.at_css('[data-testid="total-reset-charters-count"]')&.text&.strip
          expect(reset_total).to eq('3')
        end

        it 'provides weekly and monthly breakdown of reset charter completion' do
          Charter.destroy_all
          create(:charter, reset: true, completed_at: nil, created_at: 3.days.ago)
          create(:charter, reset: true, completed_at: 2.days.ago, created_at: 4.days.ago)

          get dashboard_manager_path

          expect(response.body).to include('Incomplete')
          expect(response.body).to include('Completed')
        end
      end

      context 'when viewing Group Metrics' do
        before do
          Core::Group.destroy_all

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

          doc = Nokogiri::HTML(body)
          total_card = doc.css('.card').find { |c| c.at_css('h5')&.text&.include?('Total Groups') }
          h2 = total_card&.at_css('h2')
          total_text = h2&.text&.strip
          expect(total_text).to eq('4')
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

        it 'filters check-in totals based on date range' do
          get dashboard_manager_path

          # Filtered to today only (excludes 2-months-ago photo check-in)
          get dashboard_manager_path, params: {
            check_in_start_date: Time.zone.today.to_s,
            check_in_end_date: Time.zone.today.to_s
          }

          expect(response).to have_http_status(:success)
          doc = Nokogiri::HTML(response.body)
          rows = doc.css('.check-in-type-row')
          photo_row = rows.find { |r| r.text.include?('Photo') }
          expect(photo_row).to be_present
          expect(photo_row.text).to include('0')

          text_row = rows.find { |r| r.text.include?('Text') }
          expect(text_row).to be_present
          expect(text_row.text).to include('3')
        end

        context 'when filtering by date range' do
          it 'filters check-in totals based on selected dates', :aggregate_failures do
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

          # rubocop:disable RSpec/NestedGroups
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
          # rubocop:enable RSpec/NestedGroups
        end

        context 'when viewing average check-ins per group' do
          it 'shows average check-ins per group section', :aggregate_failures do
            group = create(:group, owner: create(:user, :customer))
            member = create(:user, :customer)
            create(:group_membership, group: group, user: member)
            create(:check_in, user: member, check_in_type: :text)
            create(:check_in, user: member, check_in_type: :text)

            get dashboard_manager_path

            expect(response.body).to include('Average per Group')
            expect(response.body).to include('Active Check-Ins')
            expect(response.body).to include('Flagged Check-Ins')
          end

          it 'calculates correct average check-ins per group', :aggregate_failures do
            group_a = create(:group, owner: create(:user, :customer))
            group_b = create(:group, owner: create(:user, :customer))

            member_a = create(:user, :customer)
            member_b = create(:user, :customer)
            create(:group_membership, group: group_a, user: member_a)
            create(:group_membership, group: group_b, user: member_b)

            3.times { create(:check_in, user: member_a, check_in_type: :text) }
            create(:check_in, user: member_b, check_in_type: :text)

            get dashboard_manager_path

            doc = Nokogiri::HTML(response.body)
            card = doc.at_css('.card:has(h5:contains("Total Check-Ins"))')
            expect(card.text).to include('2.0')
          end

          it 'excludes flagged check-ins from active average', :aggregate_failures do
            group = create(:group, owner: create(:user, :customer))
            member = create(:user, :customer)
            create(:group_membership, group: group, user: member)
            create(:check_in, user: member, check_in_type: :text)
            create(:check_in, user: member, check_in_type: :text, flagged_for_deletion: true)

            get dashboard_manager_path

            doc = Nokogiri::HTML(response.body)
            card = doc.at_css('.card:has(h5:contains("Total Check-Ins"))')
            expect(card.text).to include('1.0')
            expect(card.text).to include('1.0')
          end

          it 'shows 0.0 when there are no groups' do
            Core::Group.destroy_all

            get dashboard_manager_path

            doc = Nokogiri::HTML(response.body)
            card = doc.at_css('.card:has(h5:contains("Total Check-Ins"))')
            expect(card.text).to include('0.0')
          end

          it 'counts check-ins per group when user is in multiple groups' do
            user_in_both = create(:user, :customer)
            group_a = create(:group, owner: create(:user, :customer))
            group_b = create(:group, owner: create(:user, :customer))
            create(:group_membership, group: group_a, user: user_in_both)
            create(:group_membership, group: group_b, user: user_in_both)

            4.times { create(:check_in, user: user_in_both, check_in_type: :text) }

            get dashboard_manager_path

            doc = Nokogiri::HTML(response.body)
            card = doc.at_css('.card:has(h5:contains("Total Check-Ins"))')
            expect(card.text).to include('4.0')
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

        it 'counts only customers with a check-in in the last 24 hours' do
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
          doc = Nokogiri::HTML(response.body)
          rows = doc.css('table tbody tr')
          london_row = rows.find { |r| r.text.include?('London') }
          expect(london_row).to be_present
          expect(london_row.text).to include('2')

          ny_row = rows.find { |r| r.text.include?('New York') }
          expect(ny_row).to be_present
          expect(ny_row.text).to include('1')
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
          expect(body).to include('Free Tier')
          expect(body).to include('Professional')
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
          doc = Nokogiri::HTML(response.body)
          stats = doc.at_css('.subscription-stats')
          expect(stats.text).to include('Free Tier')
          expect(stats.text).to include('Professional')
          expect(stats.text).to include('Enterprise')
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
          doc = Nokogiri::HTML(response.body)
          rows = doc.css('table tbody tr')
          ny_row = rows.find { |r| r.text.include?('New York') }
          expect(ny_row.text).to include('2')
          london_row = rows.find { |r| r.text.include?('London') }
          expect(london_row.text).to include('3')
          paris_row = rows.find { |r| r.text.include?('Paris') }
          expect(paris_row.text).to include('1')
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
        expect(response.body).to include('data-testid="privileged-dashboard"')
      end

      it 'shows the Admin Dashboard button but not the Manager Dashboard button' do
        get dashboard_manager_path
        doc = Nokogiri::HTML(response.body)
        nav_links = doc.css('.nav a').map(&:text)
        expect(nav_links).to include('Admin Dashboard')
        expect(nav_links).not_to include('Manager Dashboard')
      end
    end
  end
end
