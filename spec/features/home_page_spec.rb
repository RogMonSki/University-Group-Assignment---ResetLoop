# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Home Page' do
  before do
    visit root_path
  end

  describe 'page rendering' do
    it 'renders the landing page successfully' do
      expect(page).to have_css('[data-testid="landing-page"]')
    end

    it 'renders all major sections' do
      %w[hero-section features-section stats-section testimonials-section pricing-section faq-section
         cta-section].each do |section|
        expect(page).to have_css("[data-testid='#{section}']")
      end
    end
  end

  describe 'navigation' do
    it 'links to the dashboard' do
      expect(page).to have_link(href: /dashboard/)
    end
  end

  describe 'hero CTA' do
    it 'renders a call-to-action' do
      expect(page).to have_css('[data-testid="landing-cta"]')
    end
  end

  describe 'feature cards' do
    it 'renders feature cards with data-feature attributes' do
      expect(page).to have_css('[data-feature]', minimum: 1)
    end

    it 'includes share links with correct target and rel attributes' do
      within('[data-feature]', match: :first) do
        twitter_link = find('a[title="Share on X"]', match: :first)
        expect(twitter_link[:target]).to eq('_blank')
        expect(twitter_link[:rel]).to include('noopener')

        linkedin_link = find('a[title="Share on LinkedIn"]', match: :first)
        expect(linkedin_link[:target]).to eq('_blank')
      end
    end
  end

  describe 'stats section' do
    it 'displays statistics' do
      within('[data-testid="stats-section"]') do
        expect(page).to have_css('.stat-item', minimum: 1)
      end
    end
  end

  describe 'pricing section' do
    it 'renders pricing CTA buttons for each plan' do
      expect(page).to have_css('[data-testid="pricing-cta-free"]')
      expect(page).to have_css('[data-testid="pricing-cta-professional"]')
      expect(page).to have_css('[data-testid="pricing-cta-enterprise"]')
    end

    it 'tracks pricing interest when clicking a plan CTA', :js do
      expect do
        find('[data-testid="pricing-cta-free"]').click
      end.to change(Analytics::PricingInterest, :count).by(1)
      expect(Analytics::PricingInterest.last.plan).to eq('free')
    end
  end

  describe 'FAQ section' do
    it 'renders the FAQ section' do
      expect(page).to have_css('[data-testid="faq-section"]')
    end

    it 'shows empty state when no FAQs exist' do
      expect(page).not_to have_css('.accordion-item')
    end

    it 'shows FAQs when they exist' do
      create(:faq, :published, question: 'Test question?')
      visit root_path
      expect(page).to have_css('.accordion-item', minimum: 1)
    end

    it 'displays Load More button when more FAQs exist' do
      create_list(:faq, 6, :published)
      visit root_path
      expect(page).to have_css('[data-testid="faq-load-more"]')
    end

    it 'allows submitting a question' do
      fill_in 'Email', with: 'test@example.com'
      fill_in 'Question', with: 'How does this work?'
      click_button 'Submit Question'
      expect(page).to have_css('.alert')
      expect(Content::Faq.last.question).to eq('How does this work?')
    end
  end

  describe 'testimonials section' do
    it 'displays testimonial cards when reviews exist' do
      reviewer = create(:user, :customer)
      create_list(:review, 3, user: reviewer, name: 'R', review_title: 'T',
                              review: 'C', rating: 5, visibility: true, priority: 1)
      visit root_path
      expect(page).to have_css('[data-testid="testimonials-section"]')
      expect(page).to have_css('.testimonial-card', minimum: 1)
    end
  end

  describe 'CTA section' do
    it 'renders the CTA section' do
      expect(page).to have_css('[data-testid="cta-section"]')
    end
  end

  describe 'footer' do
    it 'renders the footer' do
      expect(page).to have_css('[data-testid="landing-footer"]')
    end

    it 'displays copyright notice with current year' do
      within('[data-testid="landing-footer"]') do
        expect(page).to have_content(Date.current.year.to_s)
      end
    end
  end
end
