# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Landing Page Tracking', type: :request do
  describe 'GET /' do
    it 'creates a Landing Page View Ahoy event' do
      # to avoid being Ignored by Ahoy
      Ahoy::Event.delete_all
      headers = { 'HTTP_USER_AGENT' => 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120.0.0.0 Safari/537.36' }

      expect do
        get landing_path, headers: headers
      end.to change { Ahoy::Event.where(name: 'Landing Page View').count }.by(1)
    end
  end
end
