# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Dashboard::Users' do
  include Devise::Test::IntegrationHelpers

  describe 'GET /dashboard/users/new' do
    context 'when not logged in' do
      it 'redirects to login page' do
        get new_dashboard_admin_user_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'denies access and redirects to root' do
        get new_dashboard_admin_user_path
        expect(response).to redirect_to(root_path)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'denies access and redirects to root' do
        get new_dashboard_admin_user_path
        expect(response).to redirect_to(root_path)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'returns a successful response' do
        get new_dashboard_admin_user_path
        expect(response).to have_http_status(:success)
      end

      it 'renders the new user form' do
        get new_dashboard_admin_user_path
        expect(response.body).to include('form')
      end

      it 'displays email field' do
        get new_dashboard_admin_user_path
        expect(response.body).to include('email')
      end

      it 'displays password field' do
        get new_dashboard_admin_user_path
        expect(response.body).to include('password')
      end

      it 'displays role dropdown' do
        get new_dashboard_admin_user_path
        expect(response.body).to include('role')
      end
    end
  end

  describe 'POST /dashboard/users' do
    context 'when not logged in' do
      it 'redirects to login page' do
        post dashboard_admin_users_path,
             params: { user: { email: 'new@example.com', password: 'password12345',
                               password_confirmation: 'password12345' } }
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'denies access and redirects to root' do
        post dashboard_admin_users_path,
             params: { user: { email: 'new@example.com', password: 'password12345',
                               password_confirmation: 'password12345' } }
        expect(response).to redirect_to(root_path)
      end

      it 'does not create a user' do
        expect do
          post dashboard_admin_users_path,
               params: { user: { email: 'new@example.com', password: 'password12345',
                                 password_confirmation: 'password12345' } }
        end.not_to change(User, :count)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'denies access and redirects to root' do
        post dashboard_admin_users_path,
             params: { user: { email: 'new@example.com', password: 'password12345',
                               password_confirmation: 'password12345' } }
        expect(response).to redirect_to(root_path)
      end

      it 'does not create a user' do
        expect do
          post dashboard_admin_users_path,
               params: { user: { email: 'new@example.com', password: 'password12345',
                                 password_confirmation: 'password12345' } }
        end.not_to change(User, :count)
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
              password: 'password12345',
              password_confirmation: 'password12345',
              role: 'customer'
            }
          }
        end

        it 'creates a new user' do
          expect do
            post dashboard_admin_users_path, params: valid_params
          end.to change(User, :count).by(1)
        end

        it 'redirects to admin dashboard' do
          post dashboard_admin_users_path, params: valid_params
          expect(response).to redirect_to(dashboard_admin_path)
        end

        it 'sets the correct role' do
          post dashboard_admin_users_path, params: valid_params
          expect(User.last.role).to eq('customer')
        end

        it 'creates user with manager role' do
          post dashboard_admin_users_path,
               params: { user: { email: 'manager@example.com', password: 'password12345',
                                 password_confirmation: 'password12345', role: 'manager' } }
          expect(User.last.role).to eq('manager')
        end

        it 'creates user with admin role' do
          post dashboard_admin_users_path,
               params: { user: { email: 'admin2@example.com', password: 'password12345',
                                 password_confirmation: 'password12345', role: 'admin' } }
          expect(User.last.role).to eq('admin')
        end

        it 'sets a flash notice on success' do
          post dashboard_admin_users_path, params: valid_params
          expect(flash[:notice]).to be_present
        end
      end

      context 'with invalid parameters' do
        it 'does not create a user with blank email' do
          expect do
            post dashboard_admin_users_path,
                 params: { user: { email: '', password: 'password12345', password_confirmation: 'password12345' } }
          end.not_to change(User, :count)
        end

        it 'renders new template when email is blank' do
          post dashboard_admin_users_path,
               params: { user: { email: '', password: 'password12345', password_confirmation: 'password12345' } }
          expect(response).to have_http_status(:unprocessable_content)
        end

        it 'does not create a user with mismatched passwords' do
          expect do
            post dashboard_admin_users_path,
                 params: { user: { email: 'user@example.com', password: 'password12345',
                                   password_confirmation: 'different' } }
          end.not_to change(User, :count)
        end

        it 'does not create a user with short password' do
          expect do
            post dashboard_admin_users_path,
                 params: { user: { email: 'user@example.com', password: '123', password_confirmation: '123' } }
          end.not_to change(User, :count)
        end

        it 'does not create a user with duplicate email' do
          create(:user, email: 'existing@example.com')
          expect do
            post dashboard_admin_users_path,
                 params: { user: { email: 'existing@example.com', password: 'password12345',
                                   password_confirmation: 'password12345' } }
          end.not_to change(User, :count)
        end
      end
    end
  end

  describe 'DELETE /dashboard/users/:id' do
    context 'when not logged in' do
      let!(:user_to_delete) { create(:user, :customer) }

      it 'redirects to login page' do
        delete dashboard_admin_user_path(user_to_delete)
        expect(response).to redirect_to(new_user_session_path)
      end

      it 'does not delete the user' do
        expect do
          delete dashboard_admin_user_path(user_to_delete)
        end.not_to change(User, :count)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }
      let!(:user_to_delete) { create(:user, :customer) }

      before { sign_in customer }

      it 'denies access and redirects to root' do
        delete dashboard_admin_user_path(user_to_delete)
        expect(response).to redirect_to(root_path)
      end

      it 'does not delete the user' do
        expect do
          delete dashboard_admin_user_path(user_to_delete)
        end.not_to change(User, :count)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }
      let!(:user_to_delete) { create(:user, :customer) }

      before { sign_in manager }

      it 'denies access and redirects to root' do
        delete dashboard_admin_user_path(user_to_delete)
        expect(response).to redirect_to(root_path)
      end

      it 'does not delete the user' do
        expect do
          delete dashboard_admin_user_path(user_to_delete)
        end.not_to change(User, :count)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }
      let!(:user_to_delete) { create(:user, :customer) }

      before { sign_in admin }

      it 'deletes the user' do
        expect do
          delete dashboard_admin_user_path(user_to_delete)
        end.to change(User, :count).by(-1)
      end

      it 'redirects to admin dashboard' do
        delete dashboard_admin_user_path(user_to_delete)
        expect(response).to redirect_to(dashboard_admin_path)
      end

      it 'sets a flash notice on success' do
        delete dashboard_admin_user_path(user_to_delete)
        expect(flash[:notice]).to be_present
      end

      it 'can delete a manager user' do
        manager_user = create(:user, :manager)
        expect do
          delete dashboard_admin_user_path(manager_user)
        end.to change(User, :count).by(-1)
      end

      it 'can delete another admin user' do
        another_admin = create(:user, :admin)
        expect do
          delete dashboard_admin_user_path(another_admin)
        end.to change(User, :count).by(-1)
      end
    end
  end

  describe 'GET /dashboard/users/:id/edit' do
    let!(:user_to_edit) { create(:user, :customer, email: 'editable@example.com') }

    context 'when not logged in' do
      it 'redirects to login page' do
        get edit_dashboard_admin_user_path(user_to_edit)
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'denies access and redirects to root' do
        get edit_dashboard_admin_user_path(user_to_edit)
        expect(response).to redirect_to(root_path)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'denies access and redirects to root' do
        get edit_dashboard_admin_user_path(user_to_edit)
        expect(response).to redirect_to(root_path)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'returns a successful response' do
        get edit_dashboard_admin_user_path(user_to_edit)
        expect(response).to have_http_status(:success)
      end

      it 'renders the edit user form' do
        get edit_dashboard_admin_user_path(user_to_edit)
        expect(response.body).to include('form')
      end

      it 'displays the user email in the form' do
        get edit_dashboard_admin_user_path(user_to_edit)
        expect(response.body).to include('editable@example.com')
      end

      it 'displays email field' do
        get edit_dashboard_admin_user_path(user_to_edit)
        expect(response.body).to include('email')
      end

      it 'displays password field' do
        get edit_dashboard_admin_user_path(user_to_edit)
        expect(response.body).to include('password')
      end

      it 'displays role dropdown' do
        get edit_dashboard_admin_user_path(user_to_edit)
        expect(response.body).to include('role')
      end

      it 'shows hint about leaving password blank' do
        get edit_dashboard_admin_user_path(user_to_edit)
        expect(response.body).to match(/[Ll]eave.*blank|password.*optional/i)
      end
    end
  end

  describe 'PATCH /dashboard/users/:id/ban' do
    context 'when not logged in' do
      let!(:user_to_ban) { create(:user, :customer) }

      it 'redirects to login page' do
        patch ban_dashboard_admin_user_path(user_to_ban)
        expect(response).to redirect_to(new_user_session_path)
      end

      it 'does not ban the user' do
        patch ban_dashboard_admin_user_path(user_to_ban)
        expect(user_to_ban.reload.banned?).to be false
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }
      let!(:user_to_ban) { create(:user, :customer) }

      before { sign_in customer }

      it 'denies access and redirects to root' do
        patch ban_dashboard_admin_user_path(user_to_ban)
        expect(response).to redirect_to(root_path)
      end

      it 'does not ban the user' do
        patch ban_dashboard_admin_user_path(user_to_ban)
        expect(user_to_ban.reload.banned?).to be false
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }
      let!(:user_to_ban) { create(:user, :customer) }

      before { sign_in manager }

      it 'denies access and redirects to root' do
        patch ban_dashboard_admin_user_path(user_to_ban)
        expect(response).to redirect_to(root_path)
      end

      it 'does not ban the user' do
        patch ban_dashboard_admin_user_path(user_to_ban)
        expect(user_to_ban.reload.banned?).to be false
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      context 'when banning an unbanned user' do
        let!(:user_to_ban) { create(:user, :customer) }

        it 'bans the user' do
          patch ban_dashboard_admin_user_path(user_to_ban)
          expect(user_to_ban.reload.banned?).to be true
        end

        it 'redirects to admin dashboard' do
          patch ban_dashboard_admin_user_path(user_to_ban)
          expect(response).to redirect_to(dashboard_admin_path)
        end

        it 'sets a flash notice' do
          patch ban_dashboard_admin_user_path(user_to_ban)
          expect(flash[:notice]).to eq('User was successfully banned.')
        end
      end

      context 'when unbanning a banned user' do
        let!(:banned_user) { create(:user, :customer, :banned) }

        it 'unbans the user' do
          patch ban_dashboard_admin_user_path(banned_user)
          expect(banned_user.reload.banned?).to be false
        end

        it 'redirects to admin dashboard' do
          patch ban_dashboard_admin_user_path(banned_user)
          expect(response).to redirect_to(dashboard_admin_path)
        end

        it 'sets a flash notice' do
          patch ban_dashboard_admin_user_path(banned_user)
          expect(flash[:notice]).to eq('User was successfully unbanned.')
        end
      end
    end
  end

  describe 'PATCH /dashboard/users/:id' do
    let!(:user_to_update) { create(:user, :customer, email: 'original@example.com') }

    context 'when not logged in' do
      it 'redirects to login page' do
        patch dashboard_admin_user_path(user_to_update), params: { user: { email: 'updated@example.com' } }
        expect(response).to redirect_to(new_user_session_path)
      end

      it 'does not update the user' do
        patch dashboard_admin_user_path(user_to_update), params: { user: { email: 'updated@example.com' } }
        expect(user_to_update.reload.email).to eq('original@example.com')
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'denies access and redirects to root' do
        patch dashboard_admin_user_path(user_to_update), params: { user: { email: 'updated@example.com' } }
        expect(response).to redirect_to(root_path)
      end

      it 'does not update the user' do
        patch dashboard_admin_user_path(user_to_update), params: { user: { email: 'updated@example.com' } }
        expect(user_to_update.reload.email).to eq('original@example.com')
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'denies access and redirects to root' do
        patch dashboard_admin_user_path(user_to_update), params: { user: { email: 'updated@example.com' } }
        expect(response).to redirect_to(root_path)
      end

      it 'does not update the user' do
        patch dashboard_admin_user_path(user_to_update), params: { user: { email: 'updated@example.com' } }
        expect(user_to_update.reload.email).to eq('original@example.com')
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      context 'with valid parameters' do
        it 'updates the user email' do
          patch dashboard_admin_user_path(user_to_update), params: { user: { email: 'updated@example.com' } }
          expect(user_to_update.reload.email).to eq('updated@example.com')
        end

        it 'updates the user role' do
          patch dashboard_admin_user_path(user_to_update),
                params: { user: { email: 'original@example.com', role: 'manager' } }
          expect(user_to_update.reload.role).to eq('manager')
        end

        it 'redirects to admin dashboard' do
          patch dashboard_admin_user_path(user_to_update), params: { user: { email: 'updated@example.com' } }
          expect(response).to redirect_to(dashboard_admin_path)
        end

        it 'sets a flash notice on success' do
          patch dashboard_admin_user_path(user_to_update), params: { user: { email: 'updated@example.com' } }
          expect(flash[:notice]).to be_present
        end

        it 'updates password when provided' do
          old_password = user_to_update.encrypted_password
          patch dashboard_admin_user_path(user_to_update),
                params: { user: { email: 'original@example.com', password: 'newpassword12345',
                                  password_confirmation: 'newpassword12345' } }
          expect(user_to_update.reload.encrypted_password).not_to eq(old_password)
        end

        it 'does not change password when left blank' do
          old_password = user_to_update.encrypted_password
          patch dashboard_admin_user_path(user_to_update),
                params: { user: { email: 'updated@example.com', password: '', password_confirmation: '' } }
          expect(user_to_update.reload.encrypted_password).to eq(old_password)
        end

        it 'can update user to admin role' do
          patch dashboard_admin_user_path(user_to_update),
                params: { user: { email: 'original@example.com', role: 'admin' } }
          expect(user_to_update.reload.role).to eq('admin')
        end
      end

      context 'with invalid parameters' do
        it 'does not update user with blank email' do
          patch dashboard_admin_user_path(user_to_update), params: { user: { email: '' } }
          expect(user_to_update.reload.email).to eq('original@example.com')
        end

        it 'renders edit template when email is blank' do
          patch dashboard_admin_user_path(user_to_update), params: { user: { email: '' } }
          expect(response).to have_http_status(:unprocessable_content)
        end

        it 'does not update user with mismatched passwords' do
          old_password = user_to_update.encrypted_password
          patch dashboard_admin_user_path(user_to_update),
                params: { user: { password: 'newpassword12345', password_confirmation: 'different' } }
          expect(user_to_update.reload.encrypted_password).to eq(old_password)
        end

        it 'does not update user with short password' do
          old_password = user_to_update.encrypted_password
          patch dashboard_admin_user_path(user_to_update),
                params: { user: { password: '123', password_confirmation: '123' } }
          expect(user_to_update.reload.encrypted_password).to eq(old_password)
        end

        it 'does not update user with duplicate email' do
          create(:user, email: 'existing@example.com')
          patch dashboard_admin_user_path(user_to_update), params: { user: { email: 'existing@example.com' } }
          expect(user_to_update.reload.email).to eq('original@example.com')
        end
      end
    end
  end
end
