# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'User Registration' do
  describe 'GET /users/sign_up' do
    it 'renders the signup form with a name field' do
      get new_user_registration_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include('name="user[name]"')
    end
  end

  describe 'POST /users' do
    it 'creates a user with the provided name' do
      expect do
        post user_registration_path, params: {
          user: {
            name: 'Test User',
            email: 'test@example.com',
            password: 'password12345',
            password_confirmation: 'password12345'
          }
        }
      end.to change(User, :count).by(1)

      user = User.find_by(email: 'test@example.com')
      expect(user).to be_present
      expect(user.name).to eq('Test User')
    end

    it 'allows registration without a name' do
      expect do
        post user_registration_path, params: {
          user: {
            email: 'noname@example.com',
            password: 'password12345',
            password_confirmation: 'password12345'
          }
        }
      end.to change(User, :count).by(1)

      user = User.find_by(email: 'noname@example.com')
      expect(user).to be_present
      expect(user.name).to be_blank
    end

    it 'rejects duplicate email' do
      create(:user, email: 'duplicate@example.com')

      expect do
        post user_registration_path, params: {
          user: {
            email: 'duplicate@example.com',
            password: 'password12345',
            password_confirmation: 'password12345'
          }
        }
      end.not_to change(User, :count)
    end

    it 'rejects mismatched passwords' do
      expect do
        post user_registration_path, params: {
          user: {
            email: 'mismatch@example.com',
            password: 'password12345',
            password_confirmation: 'different'
          }
        }
      end.not_to change(User, :count)
    end

    it 'rejects short password' do
      expect do
        post user_registration_path, params: {
          user: {
            email: 'short@example.com',
            password: '123',
            password_confirmation: '123'
          }
        }
      end.not_to change(User, :count)
    end
  end
end
