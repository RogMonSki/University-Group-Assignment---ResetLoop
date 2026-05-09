# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Devise Passwords' do
  describe 'GET /users/password/new' do
    it 'renders the forgot password page with padding' do
      get new_user_password_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Forgot your password?')
      expect(response.body).to include('p-5')
    end
  end
end
