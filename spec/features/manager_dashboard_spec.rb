# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Manager Dashboard', type: :feature, js: true do
  # NOTE: Authorization is tested in request specs (spec/requests/dashboard/manager_spec.rb).
  # These tests verify the dashboard structure and content.

  let(:manager) { create(:user, :manager) }

  before do
    # Create hover events
    FeatureEvent.create!(feature_name: 'Lightning Fast', event_type: 'hover', duration: 1500)
    FeatureEvent.create!(feature_name: 'Enterprise Security', event_type: 'hover', duration: 1200)
    FeatureEvent.create!(feature_name: 'Advanced Analytics', event_type: 'hover', duration: 1800)

    # Create share events
    FeatureEvent.create!(feature_name: 'Lightning Fast', event_type: 'share', platform: 'Twitter/X')
    FeatureEvent.create!(feature_name: 'Enterprise Security', event_type: 'share', platform: 'LinkedIn')
    FeatureEvent.create!(feature_name: 'Advanced Analytics', event_type: 'share', platform: 'Email')

    login_as(manager, scope: :user)
    visit dashboard_manager_path
  end

  describe 'page structure' do
    it 'displays the manager dashboard heading' do
      expect(page).to have_content('Manager Dashboard')
    end

    it 'displays the dashboard description' do
      expect(page).to have_content('Analytics and metrics overview')
    end
  end

  describe 'traffic metrics section' do
    it 'displays the traffic metrics heading' do
      expect(page).to have_content('Traffic Metrics')
    end

    it 'displays the visits over time card' do
      expect(page).to have_content('Page Visits Over Time')
    end

    it 'displays the visits by location card' do
      expect(page).to have_content('Page Visits by Location')
    end

    it 'shows chart placeholder' do
      expect(page).to have_content('Landing page visit trends will appear here')
    end

    it 'shows map placeholder' do
      expect(page).to have_content('No geographic data recorded yet')
    end

    it 'shows table headers' do
      expect(page).to have_content('Country')
    end
  end

  describe 'registration metrics section' do
    it 'displays the registration metrics heading' do
      expect(page).to have_content('Registration Metrics')
    end

    it 'displays the registrations over time card' do
      expect(page).to have_content('Registrations Over Time')
    end

    it 'displays the registrations by location card' do
      expect(page).to have_content('Registrations by Location')
    end
  end

  describe 'engagement metrics section' do
    it 'displays the engagement metrics heading' do
      expect(page).to have_content('Engagement Metrics')
    end

    it 'displays the feature interests card' do
      expect(page).to have_content('Feature Interests')
    end

    it 'displays feature names in interests section' do
      expect(page).to have_content('Lightning Fast')
      expect(page).to have_content('Enterprise Security')
      expect(page).to have_content('Advanced Analytics')
    end

    it 'displays the feature shares card' do
      expect(page).to have_content('Feature Shares')
    end

    it 'displays share platforms' do
      within('.manager-dashboard') do
        expect(page).to have_content(%r{twitter/x}i)
        expect(page).to have_content(/linkedin/i)
        expect(page).to have_content(/email/i)
      end
    end

    it 'displays the pricing interests card' do
      expect(page).to have_content('Pricing Interest')
    end

    it 'displays pricing tiers' do
      expect(page).to have_content('Free Tier')
      expect(page).to have_content('Professional')
      expect(page).to have_content('Enterprise')
    end
  end
end
