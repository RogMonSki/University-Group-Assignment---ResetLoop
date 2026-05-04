# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'PricingInterests' do
  describe 'POST /pricing_interest/:plan (track)' do
    it 'creates a pricing interest and redirects for a valid plan' do
      expect do
        post pricing_interest_path('free')
      end.to change(Analytics::PricingInterest, :count).by(1)

      expect(response).to redirect_to(new_user_session_path)

      interest = Analytics::PricingInterest.last
      expect(interest.plan).to eq('free')
    end

    it 'stores ip_address and user_agent' do
      headers = { 'HTTP_USER_AGENT' => 'RSpec Browser' }

      post pricing_interest_path('professional'), headers: headers

      interest = Analytics::PricingInterest.last
      expect(interest.user_agent).to eq('RSpec Browser')
      expect(interest.ip_address).to be_present
    end

    it 'does NOT create a record for an unknown plan but still redirects with an alert' do
      expect do
        post pricing_interest_path('gold')
      end.not_to change(Analytics::PricingInterest, :count)

      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to eq('Something went wrong. Please try again.')
    end
  end
end
