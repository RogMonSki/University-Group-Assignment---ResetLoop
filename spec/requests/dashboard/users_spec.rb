require 'rails_helper'

RSpec.describe 'Dashboard::Users', type: :request do
  include Devise::Test::IntegrationHelpers

  describe 'GET /dashboard/users/new' do
    context 'when not logged in' do
      it 'redirects to login page' do
        get new_dashboard_user_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'denies access and redirects to root' do
        get new_dashboard_user_path
        expect(response).to redirect_to(root_path)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'denies access and redirects to root' do
        get new_dashboard_user_path
        expect(response).to redirect_to(root_path)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'returns a successful response' do
        get new_dashboard_user_path
        expect(response).to have_http_status(:success)
      end

      it 'renders the new user form' do
        get new_dashboard_user_path
        expect(response.body).to include('Add New User')
      end

      it 'displays email field' do
        get new_dashboard_user_path
        expect(response.body).to include('Email')
      end

      it 'displays password field' do
        get new_dashboard_user_path
        expect(response.body).to include('Password')
      end

      it 'displays role dropdown' do
        get new_dashboard_user_path
        expect(response.body).to include('Role')
      end
    end
  end

  describe 'POST /dashboard/users' do
    context 'when not logged in' do
      it 'redirects to login page' do
        post dashboard_users_path, params: { user: { email: 'new@example.com', password: 'password123', password_confirmation: 'password123' } }
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'denies access and redirects to root' do
        post dashboard_users_path, params: { user: { email: 'new@example.com', password: 'password123', password_confirmation: 'password123' } }
        expect(response).to redirect_to(root_path)
      end

      it 'does not create a user' do
        expect {
          post dashboard_users_path, params: { user: { email: 'new@example.com', password: 'password123', password_confirmation: 'password123' } }
        }.not_to change(User, :count)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'denies access and redirects to root' do
        post dashboard_users_path, params: { user: { email: 'new@example.com', password: 'password123', password_confirmation: 'password123' } }
        expect(response).to redirect_to(root_path)
      end

      it 'does not create a user' do
        expect {
          post dashboard_users_path, params: { user: { email: 'new@example.com', password: 'password123', password_confirmation: 'password123' } }
        }.not_to change(User, :count)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      context 'with valid parameters' do
        let(:valid_params) do
          {
            user: {
              email: 'newuser@example.com',
              password: 'password123',
              password_confirmation: 'password123',
              role: 'customer'
            }
          }
        end

        it 'creates a new user' do
          expect {
            post dashboard_users_path, params: valid_params
          }.to change(User, :count).by(1)
        end

        it 'redirects to admin dashboard' do
          post dashboard_users_path, params: valid_params
          expect(response).to redirect_to(dashboard_admin_path)
        end

        it 'sets the correct role' do
          post dashboard_users_path, params: valid_params
          expect(User.last.role).to eq('customer')
        end

        it 'creates user with manager role' do
          post dashboard_users_path, params: { user: { email: 'manager@example.com', password: 'password123', password_confirmation: 'password123', role: 'manager' } }
          expect(User.last.role).to eq('manager')
        end

        it 'creates user with admin role' do
          post dashboard_users_path, params: { user: { email: 'admin2@example.com', password: 'password123', password_confirmation: 'password123', role: 'admin' } }
          expect(User.last.role).to eq('admin')
        end

        it 'sets a flash notice on success' do
          post dashboard_users_path, params: valid_params
          expect(flash[:notice]).to eq('User was successfully created.')
        end
      end

      context 'with invalid parameters' do
        it 'does not create a user with blank email' do
          expect {
            post dashboard_users_path, params: { user: { email: '', password: 'password123', password_confirmation: 'password123' } }
          }.not_to change(User, :count)
        end

        it 'renders new template when email is blank' do
          post dashboard_users_path, params: { user: { email: '', password: 'password123', password_confirmation: 'password123' } }
          expect(response).to have_http_status(:unprocessable_entity)
        end

        it 'does not create a user with mismatched passwords' do
          expect {
            post dashboard_users_path, params: { user: { email: 'user@example.com', password: 'password123', password_confirmation: 'different' } }
          }.not_to change(User, :count)
        end

        it 'does not create a user with short password' do
          expect {
            post dashboard_users_path, params: { user: { email: 'user@example.com', password: '123', password_confirmation: '123' } }
          }.not_to change(User, :count)
        end

        it 'does not create a user with duplicate email' do
          create(:user, email: 'existing@example.com')
          expect {
            post dashboard_users_path, params: { user: { email: 'existing@example.com', password: 'password123', password_confirmation: 'password123' } }
          }.not_to change(User, :count)
        end
      end
    end
  end

  describe 'DELETE /dashboard/users/:id' do
    context 'when not logged in' do
      let!(:user_to_delete) { create(:user, :customer) }

      it 'redirects to login page' do
        delete dashboard_user_path(user_to_delete)
        expect(response).to redirect_to(new_user_session_path)
      end

      it 'does not delete the user' do
        expect {
          delete dashboard_user_path(user_to_delete)
        }.not_to change(User, :count)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }
      let!(:user_to_delete) { create(:user, :customer) }

      before { sign_in customer }

      it 'denies access and redirects to root' do
        delete dashboard_user_path(user_to_delete)
        expect(response).to redirect_to(root_path)
      end

      it 'does not delete the user' do
        expect {
          delete dashboard_user_path(user_to_delete)
        }.not_to change(User, :count)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }
      let!(:user_to_delete) { create(:user, :customer) }

      before { sign_in manager }

      it 'denies access and redirects to root' do
        delete dashboard_user_path(user_to_delete)
        expect(response).to redirect_to(root_path)
      end

      it 'does not delete the user' do
        expect {
          delete dashboard_user_path(user_to_delete)
        }.not_to change(User, :count)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }
      let!(:user_to_delete) { create(:user, :customer) }

      before { sign_in admin }

      it 'deletes the user' do
        expect {
          delete dashboard_user_path(user_to_delete)
        }.to change(User, :count).by(-1)
      end

      it 'redirects to admin dashboard' do
        delete dashboard_user_path(user_to_delete)
        expect(response).to redirect_to(dashboard_admin_path)
      end

      it 'sets a flash notice on success' do
        delete dashboard_user_path(user_to_delete)
        expect(flash[:notice]).to eq('User was successfully deleted.')
      end

      it 'can delete a manager user' do
        manager_user = create(:user, :manager)
        expect {
          delete dashboard_user_path(manager_user)
        }.to change(User, :count).by(-1)
      end

      it 'can delete another admin user' do
        another_admin = create(:user, :admin)
        expect {
          delete dashboard_user_path(another_admin)
        }.to change(User, :count).by(-1)
      end
    end
  end
end
