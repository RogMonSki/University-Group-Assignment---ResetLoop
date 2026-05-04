# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'Feature Sharing' do
  let!(:feature_names) do
    [
      'Lightning Fast',
      'Low-Friction Proof Mechanic',
      'Reset Mechanic'
    ]
  end

  before do
    create(:feature_event, feature_name: 'Lightning Fast', event_type: 'hover', duration: 1500)
    create(:feature_event, feature_name: 'Reset Mechanic', event_type: 'hover', duration: 1200)
    create(:feature_event, feature_name: 'Lightning Fast', event_type: 'share', platform: 'Twitter/X')
    create(:feature_event, feature_name: 'Reset Mechanic', event_type: 'share', platform: 'LinkedIn')
  end

  scenario 'User can see all features on the Features page' do
    visit "#{root_path}#features"

    feature_names.each do |name|
      expect(page).to have_css("[data-feature='#{name}']")
    end
  end

  scenario 'User can click a feature share link for Twitter' do
    visit "#{root_path}#features"

    card = find("[data-feature='#{feature_names.first}']")

    within(card) do
      twitter_link = find("a[title='Share on X']", match: :first)
      expect(twitter_link[:href]).to include('twitter.com/intent/tweet')
      twitter_link.click
    end
  end

  scenario 'User can click a feature share link for LinkedIn' do
    visit "#{root_path}#features"

    card = find("[data-feature='#{feature_names.first}']")

    within(card) do
      linkedin_link = find("a[title='Share on LinkedIn']", match: :first)
      expect(linkedin_link[:href]).to include('linkedin.com/shareArticle')
      expect(linkedin_link[:href]).to include('mini=true')
      expect(linkedin_link[:href]).to include('title=')
      expect(linkedin_link[:href]).to include('summary=')
      linkedin_link.click
    end
  end

  scenario 'User can click a feature share link for Email' do
    visit "#{root_path}#features"

    card = find("[data-feature='#{feature_names.first}']")

    within(card) do
      email_link = find("a[title='Share via Email']", match: :first)
      expect(email_link[:href]).to include('mailto:')
    end
  end
end
