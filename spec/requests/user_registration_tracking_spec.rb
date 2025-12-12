# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'User registration tracking', type: :request do
  include Devise::Test::IntegrationHelpers

  describe 'POST /users' do
    let(:headers) do
      {
        'HTTP_USER_AGENT' => 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120.0.0.0 Safari/537.36',
        'Cookie' => "ahoy_visit=#{visit_record.visit_token}; ahoy_visitor=#{visit_record.visitor_token}"
      }
    end
    let(:visit_record) { create(:ahoy_visit) }

    before do
      Ahoy::Event.delete_all
      allow_any_instance_of(RegistrationsController)
        .to receive(:current_visit).and_return(visit_record)
    end

    it 'creates a user linked to the current ahoy visit and tracks an event' do
      params = {
        user: {
          email: 'new_user@example.com',
          password: 'Password123!',
          password_confirmation: 'Password123!'
        }
      }

      expect do
        post user_registration_path, params: params, headers: headers
      end.to change(User, :count).by(1)
                                 .and change { Ahoy::Event.where(name: 'user_registration').count }.by(1)

      user = User.find_by(email: 'new_user@example.com')
      expect(user.ahoy_visit).to eq(visit_record)

      event = Ahoy::Event.where(name: 'user_registration').order(:time).last
      expect(event.visit).to eq(visit_record)
    end
  end
end
