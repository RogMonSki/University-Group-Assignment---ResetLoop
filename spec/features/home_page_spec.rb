# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Home Page' do
  before do
    visit root_path
  end

  describe 'Navigation' do
    it 'displays the brand logo in the navbar' do
      within('.navbar') do
        expect(page).to have_css('.navbar-brand')
      end
    end

    it 'displays navigation links' do
      within('.navbar') do
        expect(page).to have_link('Features', href: '/#features')
        expect(page).to have_link('Testimonials', href: '/#testimonials')
        expect(page).to have_link('Pricing', href: '/#pricing')
        expect(page).to have_link('FAQ', href: '/#faq')
        expect(page).to have_link('Log In / Sign Up', href: '/dashboard')
      end
    end
  end

  describe 'Hero Section' do
    it 'displays the hero badge' do
      within('.hero-section') do
        expect(page).to have_css('.hero-badge')
      end
    end

    it 'displays the hero title' do
      within('.hero-section') do
        expect(page).to have_css('.hero-title')
        expect(page).to have_css('.highlight')
      end
    end

    it 'displays the hero subtitle' do
      within('.hero-section') do
        expect(page).to have_css('.hero-subtitle')
      end
    end

    it 'displays call-to-action buttons' do
      within('.hero-section') do
        expect(page).to have_link('Register Your Interest')
      end
    end
  end

  describe 'Features Section' do
    it 'displays the features section with header' do
      within('#features') do
        expect(page).to have_css('.section-title')
        expect(page).to have_css('.section-subtitle')
      end
    end

    it 'displays all six feature cards with titles, descriptions, and screenshots' do
      within('#features') do
        expect(page).to have_css('.feature-card', count: 6)

        all('.feature-card').each do |card|
          within(card) do
            expect(page).to have_css('.feature-title')
            expect(page).to have_css('.feature-description')
            expect(page).to have_css('.feature-screenshot')
          end
        end
      end
    end

    it 'displays share buttons on feature cards' do
      feature_cards = all('.feature-card')
      expect(feature_cards.count).to eq(6)

      feature_cards.each do |card|
        within(card) do
          expect(page).to have_css('.feature-share')
          expect(page).to have_css('.bi-twitter-x')
          expect(page).to have_css('.bi-linkedin')
          expect(page).to have_css('.bi-envelope-fill')
        end
      end
    end

    it 'has correct Twitter share links for features', :aggregate_failures do
      within('#features') do
        twitter_links = all('a[href*="twitter.com/intent/tweet"]')
        expect(twitter_links.count).to eq(6)

        twitter_links.each do |link|
          expect(link[:href]).to include('twitter.com/intent/tweet')
          expect(link[:href]).to include('text=')
          expect(link[:href]).to include('url=')
          expect(link[:target]).to eq('_blank')
          expect(link[:rel]).to include('noopener')
        end
      end
    end

    it 'has correct LinkedIn share links for features' do
      within('#features') do
        linkedin_links = all('a[href*="linkedin.com/shareArticle"]')
        expect(linkedin_links.count).to eq(6)

        linkedin_links.each do |link|
          expect(link[:href]).to include('linkedin.com/shareArticle')
          expect(link[:href]).to include('mini=true')
          expect(link[:href]).to include('url=')
          expect(link[:href]).to include('title=')
          expect(link[:href]).to include('summary=')
          expect(link[:target]).to eq('_blank')
          expect(link[:rel]).to include('noopener')
        end
      end
    end

    it 'has correct email share links for features' do
      within('#features') do
        email_links = all('a[href^="mailto:"]')
        expect(email_links.count).to eq(6)

        email_links.each do |link|
          expect(link[:href]).to include('mailto:?subject=')
          expect(link[:href]).to include('body=')
        end
      end
    end

    it 'has data-feature attributes on feature cards' do
      within('#features') do
        feature_cards = all('[data-feature]')
        expect(feature_cards.count).to eq(6)
        feature_cards.each do |card|
          expect(card['data-feature']).not_to be_empty
        end
      end
    end
  end

  describe 'Stats Section' do
    it 'displays four statistics with numbers and labels' do
      within('.stats-section') do
        expect(page).to have_css('.stat-item', count: 4)

        all('.stat-item').each do |item|
          within(item) do
            expect(page).to have_css('.stat-number')
            expect(page).to have_css('.stat-label')
          end
        end
      end
    end
  end

  describe 'Testimonials Section' do
    let(:reviewer) { create(:user, :customer) }

    before do
      create_list_of_reviews(reviewer)
      visit root_path
    end

    it 'displays the testimonials section header' do
      within('#testimonials') do
        expect(page).to have_css('.section-title')
      end
    end

    it 'displays all three testimonial cards' do
      within('#testimonials') do
        expect(page).to have_css('.testimonial-card', count: 3)
      end
    end

    it 'displays testimonial content within each card' do
      within('#testimonials') do
        all('.testimonial-card').each do |card|
          within(card) do
            expect(page).to have_css('.testimonial-text')
            expect(page).to have_css('.testimonial-author')
          end
        end
      end
    end

    it 'displays star ratings' do
      testimonial_cards = all('.testimonial-card')
      expect(testimonial_cards.count).to eq(3)

      testimonial_cards.each do |card|
        within(card) do
          stars = all('.bi-star-fill')
          expect(stars.count).to eq(5)
        end
      end
    end

    it 'displays mobile review navigation buttons' do
      expect(page).to have_css('#mobile-review-nav')
      expect(page).to have_button('Previous', disabled: true)
      expect(page).to have_button('Next')
      expect(page).to have_css('#mobile-review-counter', text: '1 / 3')
    end
  end

  describe 'Pricing Section' do
    it 'displays the pricing section with header' do
      within('#pricing') do
        expect(page).to have_css('.section-title')
        expect(page).to have_css('.section-subtitle')
      end
    end

    it 'displays all three pricing tiers' do
      within('#pricing') do
        expect(page).to have_css('.pricing-card', count: 3)
      end
    end

    it 'displays pricing card details for each tier' do
      within('#pricing') do
        all('.pricing-card').each do |card|
          within(card) do
            expect(page).to have_css('.pricing-name')
            expect(page).to have_css('.price-amount')
            expect(page).to have_css('.pricing-features')
          end
        end
      end
    end

    it 'highlights one plan as featured' do
      within('#pricing') do
        expect(page).to have_css('.pricing-card.featured', count: 1)
        expect(page).to have_css('.pricing-badge')
      end
    end

    it 'displays pricing features as list items' do
      within('#pricing') do
        all('.pricing-card').each do |card|
          within(card) do
            expect(page).to have_css('.pricing-features li', minimum: 1)
          end
        end
      end
    end

    it 'displays call-to-action buttons for each plan' do
      within('#pricing') do
        expect(page).to have_button('Get Started', count: 3)
      end
    end
  end

  describe 'FAQ Section' do
    it 'displays the FAQ section with header' do
      within('#faq') do
        expect(page).to have_css('.section-title')
      end
    end

    it 'displays the FAQ accordion container' do
      expect(page).to have_css('.faq-accordion')
    end

    it 'shows empty state when no FAQs exist' do
      within('#faq') do
        expect(page).not_to have_css('.accordion-item')
      end
    end

    it 'displays Load More button when more FAQs exist' do
      create_list(:faq, 6, :published)
      visit root_path

      within('#faq') do
        expect(page).to have_link('Load More')
      end
    end
  end

  describe 'CTA Section' do
    it 'displays the call-to-action section with title and subtitle' do
      within('.cta-section') do
        expect(page).to have_css('.cta-title')
        expect(page).to have_css('.cta-subtitle')
        expect(page).to have_link('Register your interest')
      end
    end
  end

  describe 'Footer' do
    it 'displays the footer brand' do
      within('.landing-footer') do
        expect(page).to have_css('.footer-brand')
        expect(page).to have_css('.footer-description')
      end
    end

    it 'displays footer link sections' do
      within('.landing-footer') do
        expect(page).to have_css('.footer-links')
        expect(page).to have_css('.footer-links h5', minimum: 4)
      end
    end

    it 'displays product links' do
      within('.landing-footer') do
        expect(page).to have_link('Features')
        expect(page).to have_link('Pricing')
        expect(page).to have_link('Integrations')
        expect(page).to have_link('Changelog')
      end
    end

    it 'displays company links' do
      within('.landing-footer') do
        expect(page).to have_link('About Us')
        expect(page).to have_link('Careers')
        expect(page).to have_link('Blog')
        expect(page).to have_link('Press')
      end
    end

    it 'displays legal links' do
      within('.landing-footer') do
        expect(page).to have_link('Privacy Policy')
        expect(page).to have_link('Terms of Service')
        expect(page).to have_link('Cookie Policy')
        expect(page).to have_link('GDPR')
      end
    end

    it 'displays copyright notice with current year' do
      within('.landing-footer') do
        expect(page).to have_css('.footer-copyright', text: Date.current.year.to_s)
      end
    end

    it 'displays social share links' do
      within('.footer-social') do
        expect(page).to have_css('.bi-twitter-x')
        expect(page).to have_css('.bi-linkedin')
        expect(page).to have_css('.bi-envelope-fill')
      end
    end

    it 'has correct Twitter share link in footer' do
      within('.footer-social') do
        twitter_link = find('a[href*="twitter.com/intent/tweet"]')
        expect(twitter_link[:href]).to include('twitter.com/intent/tweet')
        expect(twitter_link[:target]).to eq('_blank')
      end
    end

    it 'has correct LinkedIn share link in footer' do
      within('.footer-social') do
        linkedin_link = find('a[href*="linkedin.com/shareArticle"]')
        expect(linkedin_link[:href]).to include('linkedin.com/shareArticle')
        expect(linkedin_link[:href]).to include('mini=true')
        expect(linkedin_link[:target]).to eq('_blank')
      end
    end

    it 'has correct email share link in footer' do
      within('.footer-social') do
        email_link = find('a[href^="mailto:"]')
        expect(email_link[:href]).to include('mailto:')
      end
    end
  end

  describe 'Page Structure' do
    it 'has correct page layout', :aggregate_failures do
      expect(page).to have_css('.landing-page')
      expect(page).to have_css('.hero-section')
      expect(page).to have_css('.features-section')
      expect(page).to have_css('.stats-section')
      expect(page).to have_css('.testimonials-section')
      expect(page).to have_css('.pricing-section')
      expect(page).to have_css('.faq-section')
      expect(page).to have_css('.cta-section')
      expect(page).to have_css('.landing-footer')
    end
  end

  private

  def create_list_of_reviews(reviewer)
    3.times do |i|
      create(:review,
             user: reviewer,
             name: "Reviewer #{i}",
             review_title: "Review Title #{i}",
             review: "This is a test review number #{i} with enough content.",
             rating: 5,
             visibility: true,
             priority: i + 1)
    end
  end
end
