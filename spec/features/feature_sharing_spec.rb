# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'Feature Sharing' do
  before { visit "#{root_path}#features" }

  it 'renders feature cards with data-feature attributes' do
    expect(page).to have_css('[data-feature]', minimum: 1)
  end

  it 'includes share links on feature cards' do
    within('[data-feature]', match: :first) do
      expect(page).to have_css('a[href*="twitter.com/intent/tweet"]')
      expect(page).to have_css('a[href*="linkedin.com/shareArticle"]')
      expect(page).to have_css('a[href^="mailto:"]')
    end
  end

  it 'share links open in new tabs with security attributes' do
    within('[data-feature]', match: :first) do
      twitter_link = find('a[title="Share on X"]', match: :first)
      expect(twitter_link[:target]).to eq('_blank')
      expect(twitter_link[:rel]).to include('noopener')
    end
  end
end
