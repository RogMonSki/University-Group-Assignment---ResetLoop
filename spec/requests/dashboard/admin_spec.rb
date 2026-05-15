# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Admin Dashboard' do
  include Devise::Test::IntegrationHelpers

  describe 'GET /dashboard/admin' do
    context 'when not logged in' do
      it 'redirects to login page' do
        get dashboard_admin_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'denies access' do
        get dashboard_admin_path
        expect(response).to redirect_to(root_path)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'denies access' do
        get dashboard_admin_path
        expect(response).to redirect_to(root_path)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, role: :admin) }
      let(:customer) { create(:user, role: :customer, name: 'John Doe') }

      before { sign_in admin }

      it 'returns a successful response' do
        get dashboard_admin_path
        expect(response).to have_http_status(:success)
      end

      it 'renders the admin dashboard' do
        get dashboard_admin_path
        expect(response.body).to include('data-testid="privileged-dashboard"')
      end

      it 'contains expected sections' do
        get dashboard_admin_path
        %w[users content registrations groups].each do |section|
          expect(response.body).to include("id=\"#{section}\"")
        end
      end

      it 'shows the Manager Dashboard button but not the Admin Dashboard button' do
        get dashboard_admin_path
        doc = response.parsed_body
        nav_links = doc.css('.nav a').map(&:text)
        expect(nav_links).to include('Manager Dashboard')
        expect(nav_links).not_to include('Admin Dashboard')
      end

      it 'shows check-ins for today by default' do
        customer = create(:user, :customer)
        check_in = create(:check_in, user: customer, created_at: Time.current)
        get dashboard_admin_path
        expect(response.body).to include(check_in.title)
      end

      it 'does not show check-ins from other days by default' do
        customer = create(:user, :customer)
        old_check_in = create(:check_in, user: customer, created_at: 2.days.ago)
        get dashboard_admin_path
        expect(response.body).not_to include(old_check_in.title)
      end

      it 'shows check-ins for a specific date when provided' do
        customer = create(:user, :customer)
        check_in = create(:check_in, user: customer, created_at: 2.days.ago)
        get dashboard_admin_path, params: { date: 2.days.ago.to_date.to_s }
        expect(response.body).to include(check_in.title)
      end

      it 'defaults to today when an invalid date is provided' do
        get dashboard_admin_path, params: { date: 'not-a-date' }
        expect(response).to have_http_status(:success)
      end

      it 'loads and displays personal and group charters' do
        create(:charter, :solo, user: customer, name: "John Doe's Charter")
        create(:charter, name: 'Fitness Fanatics')

        get dashboard_admin_path

        expect(response).to be_successful
        expect(response.body).to include('John Doe&#39;s Charter')
        expect(response.body).to include('Fitness Fanatics')
      end

      it 'displays charter type column with Standard and Reset labels' do
        create(:charter, :solo, user: customer, name: 'Standard Charter', reset: false)
        create(:charter, :solo, user: customer, name: 'Reset Charter', reset: true)

        get dashboard_admin_path

        expect(response).to be_successful
        doc = response.parsed_body
        type_labels = doc.css('[data-testid="charter-type"]').map(&:text)
        expect(type_labels).to include('Standard')
        expect(type_labels).to include('Reset')
      end

      it 'shows the Type column header' do
        get dashboard_admin_path
        doc = response.parsed_body
        type_header = doc.css('th, td').find { |node| node.text.strip == 'Type' }
        expect(type_header).to be_present
      end

      it 'paginates reviews when more than 10 exist' do
        create_list(:review, 12, priority: 0)
        get dashboard_admin_path
        expect(response).to be_successful
        doc = response.parsed_body
        review_rows = doc.css('#admin-reviews-table tbody tr')
        expect(review_rows.length).to eq(10)
      end

      it 'supports reviews_page param for pagination' do
        create_list(:review, 12, priority: 0)
        get dashboard_admin_path, params: { reviews_page: 2 }
        expect(response).to be_successful
        doc = response.parsed_body
        review_rows = doc.css('#admin-reviews-table tbody tr')
        expect(review_rows.length).to eq(2)
      end

      it 'paginates featured reviews when more than 10 exist' do
        create_list(:review, 12, priority: 1)
        get dashboard_admin_path
        expect(response).to be_successful
        doc = response.parsed_body
        review_rows = doc.css('#admin-featured-reviews-table tbody tr')
        expect(review_rows.length).to eq(10)
      end

      it 'supports featured_reviews_page param for pagination' do
        create_list(:review, 15, priority: 1)
        get dashboard_admin_path, params: { featured_reviews_page: 2 }
        expect(response).to be_successful
        doc = response.parsed_body
        review_rows = doc.css('#admin-featured-reviews-table tbody tr')
        expect(review_rows.length).to eq(5)
      end

      it 'returns empty set for a page beyond available data' do
        create_list(:review, 12, priority: 0)
        get dashboard_admin_path, params: { reviews_page: 3 }
        expect(response).to be_successful
        doc = response.parsed_body
        review_rows = doc.css('#admin-reviews-table tbody tr')
        expect(review_rows.length).to eq(0)
      end

      it 'defaults to page 1 when reviews_page is non-integer' do
        create_list(:review, 12, priority: 0)
        get dashboard_admin_path, params: { reviews_page: 'xyz' }
        expect(response).to be_successful
        doc = response.parsed_body
        review_rows = doc.css('#admin-reviews-table tbody tr')
        expect(review_rows.length).to eq(10)
      end

      it 'defaults to page 1 when reviews_page is negative' do
        create_list(:review, 12, priority: 0)
        get dashboard_admin_path, params: { reviews_page: -1 }
        expect(response).to be_successful
        doc = response.parsed_body
        review_rows = doc.css('#admin-reviews-table tbody tr')
        expect(review_rows.length).to eq(10)
      end

      it 'loads and displays groups' do
        create(:group, name: 'Admin Test Group', owner: customer)

        get dashboard_admin_path

        expect(response).to be_successful
        doc = response.parsed_body
        group_names = doc.css('table tbody tr td:first-child').map(&:text)
        expect(group_names).to include('Admin Test Group')
      end

      it 'does not show deleted groups' do
        group = create(:group, name: 'Deleted Group', owner: customer)
        group.destroy

        get dashboard_admin_path

        doc = response.parsed_body
        group_names = doc.css('table tbody tr td:first-child').map(&:text)
        expect(group_names).not_to include('Deleted Group')
      end
    end
  end

  describe 'GET /dashboard/admin/journey/:id' do
    let(:admin) { create(:user, :admin) }
    let!(:interest) { create(:interest, email: 'test@example.com', ip_address: '192.168.1.1') }

    context 'when not logged in' do
      it 'redirects to login page' do
        get journey_dashboard_admin_path(id: interest.id)
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as admin' do
      before { sign_in admin }

      it 'returns a successful response' do
        get journey_dashboard_admin_path(id: interest.id)
        expect(response).to have_http_status(:success)
      end

      it 'shows page visits for the interest IP' do
        create(:page_visit, ip_address: interest.ip_address, page_url: '/')
        get journey_dashboard_admin_path(id: interest.id)
        expect(response).to have_http_status(:success)
      end
    end
  end
end
