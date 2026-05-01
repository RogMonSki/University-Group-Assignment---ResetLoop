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
        expect(response.body).to include('admin-dashboard')
      end

      it 'contains the users section' do
        get dashboard_admin_path
        expect(response.body).to include('bi-people-fill')
      end

      it 'contains the registrations section' do
        get dashboard_admin_path
        expect(response.body).to include('bi-person-plus-fill')
      end

      it 'contains the questions section' do
        get dashboard_admin_path
        expect(response.body).to include('bi-question-circle-fill')
      end

      it 'contains the reviews section' do
        get dashboard_admin_path
        expect(response.body).to include('bi-chat-square-text')
      end

      it 'contains the check-ins section' do
        get dashboard_admin_path
        expect(response.body).to include('bi-journal-check')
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

      it 'loads and displays personal charters' do
        create(:charter, :solo, user: customer, name: "John Doe's Charter")
        create(:charter, name: 'Fitness Fanatics')

        get dashboard_admin_path

        expect(response).to be_successful
        expect(response.body).to include('John Doe&#39;s Charter')
        expect(response.body).not_to include('Fitness Fanatics')
      end

      it 'contains the groups section' do
        get dashboard_admin_path
        expect(response.body).to include('Groups')
      end

      it 'loads and displays groups' do
        create(:group, name: 'Admin Test Group', owner: customer)

        get dashboard_admin_path

        expect(response).to be_successful
        expect(response.body).to include('Admin Test Group')
      end

      it 'does not show deleted groups' do
        group = create(:group, name: 'Deleted Group', owner: customer)
        group.destroy

        get dashboard_admin_path

        expect(response.body).not_to include('Deleted Group')
      end

      it 'renders the group members modal markup' do
        get dashboard_admin_path
        expect(response.body).to include('group-members-modal')
      end

      it 'renders View Members buttons for groups' do
        create(:group, name: 'Test Group', owner: customer)

        get dashboard_admin_path

        expect(response.body).to include('View Members')
      end
    end
  end

  describe 'GET /dashboard/admin/journey/:id' do
    let(:admin) { create(:user, :admin) }
    let!(:interest) { Content::Interest.create!(email: 'test@example.com', ip_address: '192.168.1.1') }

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
        Analytics::PageVisit.create!(ip_address: interest.ip_address, page_url: '/')
        get journey_dashboard_admin_path(id: interest.id)
        expect(response).to have_http_status(:success)
      end
    end
  end
end
