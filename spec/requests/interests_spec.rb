# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Interests', type: :request do
  include Devise::Test::IntegrationHelpers

  let(:customer) { create(:user, :customer) }

  describe 'POST /interests' do
    context 'when not logged in' do
      it 'redirects to login' do
        post interests_path, params: { interest: { email: 'test@example.com' } }
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      before { sign_in customer }

      context 'with valid params' do
        let(:valid_params) do
          {
            interest: {
              username: 'testuser',
              email: 'test@example.com',
              phone: '1234567890',
              details: 'I am interested in this product'
            }
          }
        end

        it 'creates a new interest record' do
          expect do
            post interests_path, params: valid_params
          end.to change(Interest, :count).by(1)
        end

        it 'redirects to dashboard with success notice' do
          post interests_path, params: valid_params
          expect(response).to redirect_to(dashboard_path)
        end

        it 'saves the interest details' do
          post interests_path, params: valid_params
          interest = Interest.last
          expect(interest.email).to eq('test@example.com')
          expect(interest.username).to eq('testuser')
        end
      end

      context 'when save fails' do
        it 'redirects to register_interest_path with alert' do
          allow_any_instance_of(Interest).to receive(:save).and_return(false)

          post interests_path, params: { interest: { email: 'test@example.com' } }
          expect(response).to redirect_to(register_interest_path)
        end
      end
    end
  end
end
