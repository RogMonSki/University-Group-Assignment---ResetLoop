# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Devise Passwords' do
  describe 'GET /users/password/new' do
    it 'renders the forgot password page' do
      get new_user_password_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Forgot your password?')
    end
  end
end
