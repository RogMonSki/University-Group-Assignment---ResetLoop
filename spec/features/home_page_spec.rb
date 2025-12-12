# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Home Page', type: :feature do
  before do
    visit root_path
  end

  describe 'Navigation' do
    it 'displays the brand logo' do
      within('.navbar') do
        expect(page).to have_content('ResetLoop')
        expect(page).to have_content('Project')
      end
    end

    it 'displays navigation links' do
      within('.navbar') do
        expect(page).to have_link('Features', href: '/#features')
        expect(page).to have_link('Testimonials', href: '/#testimonials')
        expect(page).to have_link('Pricing', href: '/#pricing')
        expect(page).to have_link('FAQ', href: '/#faq')
        expect(page).to have_link('Get Started')
      end
    end
  end

  describe 'Hero Section' do
    it 'displays the hero badge' do
      within('.hero-section') do
        expect(page).to have_content('Beta now open')
      end
    end

    it 'displays the hero title' do
      within('.hero-section') do
        expect(page).to have_content('Habits that stick, without guilt.')
        expect(page).to have_content('with ResetLoop')
      end
    end

    it 'displays the hero subtitle' do
      within('.hero-section') do
        expect(page).to have_content('A social habit app that turns guilt into action')
      end
    end

    it 'displays call-to-action buttons' do
      within('.hero-section') do
        expect(page).to have_link('Register Interest')
        # Watch Demo button was removed from the hero section
      end
    end
  end

  describe 'Features Section' do
    it 'displays the features section header' do
      within('#features') do
        expect(page).to have_content('Features')
        expect(page).to have_content('Habits made achievable, not overwhelming.')
      end
    end

    it 'displays all three feature cards' do
      within('#features') do
        expect(page).to have_content('Lightning Fast')
        expect(page).to have_content('Low-Friction Proof Mechanic')
        expect(page).to have_content('Reset Mechanic')
        # Only 3 features are currently displayed
      end
    end

    it 'displays feature descriptions' do
      within('#features') do
        expect(page).to have_content('Social contract check-ins')
        expect(page).to have_content('5-second daily check-ins')
        expect(page).to have_content('structured restart plan')
        # Only 3 features are currently displayed
      end
    end

    it 'displays share buttons on feature cards' do
      feature_cards = all('.feature-card')
      expect(feature_cards.count).to eq(6)

      feature_cards.each do |card|
        within(card) do
          expect(page).to have_css('.feature-share')
          expect(page).to have_content('Share:')
          expect(page).to have_css('.bi-twitter-x')
          expect(page).to have_css('.bi-linkedin')
          expect(page).to have_css('.bi-envelope-fill')
        end
      end
    end

    it 'has correct Twitter share links for features' do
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
        linkedin_links = all('a[href*="linkedin.com/sharing"]')
        expect(linkedin_links.count).to eq(6)

        linkedin_links.each do |link|
          expect(link[:href]).to include('linkedin.com/sharing/share-offsite')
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
  end

  describe 'Stats Section' do
    it 'displays all statistics' do
      within('.stats-section') do
        expect(page).to have_content('10K+')
        expect(page).to have_content('Active Users')
        expect(page).to have_content('99.9%')
        expect(page).to have_content('Uptime')
        expect(page).to have_content('50M+')
        expect(page).to have_content('Tasks Completed')
        expect(page).to have_content('4.9/5')
        expect(page).to have_content('User Rating')
      end
    end
  end

  describe 'Testimonials Section' do
    let(:reviewer) { create(:user, :customer) }

    before do
      # Create featured reviews that will appear on the home page
      Review.create!(
        user: reviewer,
        name: 'Sarah Mitchell, CEO, TechStart Inc.',
        review_title: 'Game Changer',
        review: 'ResetLoop gave our team a 40% increase in productivity. The accountability features are incredible.',
        rating: 5,
        visibility: true,
        priority: 1
      )
      Review.create!(
        user: reviewer,
        name: 'James Davidson, CTO, InnovateLabs',
        review_title: 'Best Investment',
        review: 'The best investment we made this year. Our team collaboration has never been better.',
        rating: 5,
        visibility: true,
        priority: 2
      )
      Review.create!(
        user: reviewer,
        name: 'Emily Watson, Product Manager, DataFlow',
        review_title: 'Outstanding Support',
        review: 'Outstanding support team and an intuitive interface. Highly recommended for any team.',
        rating: 5,
        visibility: true,
        priority: 3
      )
      visit root_path
    end

    it 'displays the testimonials section header' do
      within('#testimonials') do
        expect(page).to have_content('Powered by community, not willpower')
      end
    end

    it 'displays all three testimonials' do
      within('#testimonials') do
        expect(page).to have_content('Sarah Mitchell, CEO, TechStart Inc.')
        expect(page).to have_content('James Davidson, CTO, InnovateLabs')
        expect(page).to have_content('Emily Watson, Product Manager, DataFlow')
      end
    end

    it 'displays testimonial quotes' do
      within('#testimonials') do
        expect(page).to have_content('40% increase in productivity')
        expect(page).to have_content('best investment')
        expect(page).to have_content('Outstanding support')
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
  end

  describe 'Pricing Section' do
    it 'displays the pricing section header' do
      within('#pricing') do
        expect(page).to have_content('Start free. Grow with your group.')
        expect(page).to have_content('Clear plans for individuals, teams, and communities.')
      end
    end

    it 'displays all three pricing tiers' do
      within('#pricing') do
        expect(page).to have_content('Free')
        expect(page).to have_content('Professional')
        expect(page).to have_content('Enterprise')
      end
    end

    it 'displays pricing amounts' do
      within('#pricing') do
        expect(page).to have_content('£0')
        expect(page).to have_content('£13')
        expect(page).to have_content('£25')
      end
    end

    it 'highlights the Professional plan as most popular' do
      within('#pricing') do
        expect(page).to have_css('.pricing-card.featured')
        expect(page).to have_content('Most Popular')
      end
    end

    it 'displays pricing features' do
      within('#pricing') do
        expect(page).to have_content('Groups up to 5 members')
        expect(page).to have_content('Groups up to 20 members')
        expect(page).to have_content('Groups up to 100 members')
        expect(page).to have_content('leaderboard')
        expect(page).to have_content('logs')
      end
    end

    it 'displays call-to-action buttons for each plan' do
      within('#pricing') do
        # Pricing CTAs are now button elements inside forms, not links
        expect(page).to have_button('Get Started', count: 2)
        expect(page).to have_button('Contact Sales')
      end
    end
  end

  describe 'FAQ Section' do
    it 'displays the FAQ section header' do
      expect(page).to have_content('Frequently Asked Questions')
    end

    it 'displays the FAQ accordion' do
      expect(page).to have_css('.faq-accordion')
    end

    it 'shows no FAQs message when empty' do
      expect(page).to have_content('No FAQs available yet')
    end
  end

  describe 'CTA Section' do
    it 'displays the call-to-action section' do
      within('.cta-section') do
        expect(page).to have_content('Ready to build habits that actually stick?')
        expect(page).to have_content('Join ResetLoop today')
        expect(page).to have_link('Register Interest')
      end
    end
  end

  describe 'Footer' do
    it 'displays the footer brand' do
      within('.landing-footer') do
        expect(page).to have_content('ResetLoop')
        expect(page).to have_content('Empowering teams to work smarter')
      end
    end

    it 'displays footer link sections' do
      within('.landing-footer') do
        expect(page).to have_content('Product')
        expect(page).to have_content('Company')
        expect(page).to have_content('Resources')
        expect(page).to have_content('Legal')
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
        expect(page).to have_content("© #{Date.current.year} ResetLoop Project")
      end
    end

    it 'displays social share links' do
      within('.footer-social') do
        expect(page).to have_content('Share:')
        expect(page).to have_css('.bi-twitter-x')
        expect(page).to have_css('.bi-linkedin')
        expect(page).to have_css('.bi-envelope-fill')
      end
    end

    it 'has correct Twitter share link in footer' do
      within('.footer-social') do
        twitter_link = find('a[href*="twitter.com/intent/tweet"]')
        expect(twitter_link[:href]).to include('twitter.com/intent/tweet')
        expect(twitter_link[:href]).to include('Check out ResetLoop Project')
        expect(twitter_link[:target]).to eq('_blank')
      end
    end

    it 'has correct LinkedIn share link in footer' do
      within('.footer-social') do
        linkedin_link = find('a[href*="linkedin.com/sharing"]')
        expect(linkedin_link[:href]).to include('linkedin.com/sharing/share-offsite')
        expect(linkedin_link[:target]).to eq('_blank')
      end
    end

    it 'has correct email share link in footer' do
      within('.footer-social') do
        email_link = find('a[href^="mailto:"]')
        expect(email_link[:href]).to include('mailto:?subject=Check out ResetLoop Project')
        expect(email_link[:href]).to include('body=')
      end
    end
  end

  describe 'Page Structure' do
    it 'has correct page layout' do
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
end
