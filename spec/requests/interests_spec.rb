# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Interests' do
  include Devise::Test::IntegrationHelpers

  let(:customer) { create(:user, :customer) }

  describe 'GET /interests/new' do
    context 'when not logged in' do
      it 'returns a successful response' do
        get new_interests_path
        expect(response).to have_http_status(:success)
      end
    end

    context 'when logged in as customer' do
      before { sign_in customer }

      it 'returns a successful response' do
        get new_interests_path
        expect(response).to have_http_status(:success)
      end

      it 'displays the registration form' do
        get new_interests_path
        expect(response.body).to include('interest')
      end
    end
  end

  describe 'POST /interests' do
    context 'when not logged in' do
      it 'creates a new interest record' do
        expect do
          post interests_path, params: { interest: { email: 'test@example.com' } }
        end.to change(Content::Interest, :count).by(1)
      end

      it 'redirects to root path with success notice' do
        post interests_path, params: { interest: { email: 'test@example.com' } }
        expect(response).to redirect_to(root_path)
        expect(flash[:notice]).to eq('Successfully registered interest. Thank you!')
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
          end.to change(Content::Interest, :count).by(1)
        end

        it 'redirects to root path with success notice' do
          post interests_path, params: valid_params
          expect(response).to redirect_to(root_path)
        end

        it 'saves the interest details' do
          post interests_path, params: valid_params
          interest = Content::Interest.last
          expect(interest.email).to eq('test@example.com')
          expect(interest.username).to eq('testuser')
        end

        it 'stores the IP address' do
          post interests_path, params: valid_params
          expect(Content::Interest.last.ip_address).to be_present
        end
      end

      context 'when save fails' do
        it 'redirects to new_interests_path with alert' do
          allow_any_instance_of(Content::Interest).to receive(:save).and_return(false)

          post interests_path, params: { interest: { email: 'test@example.com' } }
          expect(response).to redirect_to(new_interests_path)
        end
      end
    end
  end
end
