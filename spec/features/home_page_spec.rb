require 'rails_helper'

RSpec.describe 'Home Page', type: :feature do
  before do
    visit root_path
  end

  describe 'Navigation' do
    it 'displays the brand logo' do
      within('.navbar') do
        expect(page).to have_content('Genesys')
        expect(page).to have_content('Project')
      end
    end

    it 'displays navigation links' do
      within('.navbar') do
        expect(page).to have_link('Features', href: '#features')
        expect(page).to have_link('Testimonials', href: '#testimonials')
        expect(page).to have_link('Pricing', href: '#pricing')
        expect(page).to have_link('FAQ', href: '#faq')
        expect(page).to have_link('Get Started')
      end
    end
  end

  describe 'Hero Section' do
    it 'displays the hero badge' do
      within('.hero-section') do
        expect(page).to have_content('New: AI-Powered Features')
      end
    end

    it 'displays the hero title' do
      within('.hero-section') do
        expect(page).to have_content('Transform Your Workflow')
        expect(page).to have_content('with Genesys')
      end
    end

    it 'displays the hero subtitle' do
      within('.hero-section') do
        expect(page).to have_content('Streamline your processes, boost productivity')
      end
    end

    it 'displays call-to-action buttons' do
      within('.hero-section') do
        expect(page).to have_link('Start Free Trial')
        expect(page).to have_link('Watch Demo')
      end
    end
  end

  describe 'Features Section' do
    it 'displays the features section header' do
      within('#features') do
        expect(page).to have_content('Why Choose Genesys?')
        expect(page).to have_content('Discover the powerful features')
      end
    end

    it 'displays all six feature cards' do
      within('#features') do
        expect(page).to have_content('Lightning Fast')
        expect(page).to have_content('Enterprise Security')
        expect(page).to have_content('Advanced Analytics')
        expect(page).to have_content('Easy Integration')
        expect(page).to have_content('Team Collaboration')
        expect(page).to have_content('AI Automation')
      end
    end

    it 'displays feature descriptions' do
      within('#features') do
        expect(page).to have_content('blazing-fast performance')
        expect(page).to have_content('Bank-grade encryption')
        expect(page).to have_content('real-time dashboards')
        expect(page).to have_content('100+ popular tools')
        expect(page).to have_content('built-in collaboration tools')
        expect(page).to have_content('machine learning')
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
    it 'displays the testimonials section header' do
      within('#testimonials') do
        expect(page).to have_content('Loved by Teams Worldwide')
      end
    end

    it 'displays all three testimonials' do
      within('#testimonials') do
        expect(page).to have_content('Sarah Mitchell')
        expect(page).to have_content('CEO, TechStart Inc.')
        expect(page).to have_content('James Davidson')
        expect(page).to have_content('CTO, InnovateLabs')
        expect(page).to have_content('Emily Watson')
        expect(page).to have_content('Product Manager, DataFlow')
      end
    end

    it 'displays testimonial quotes' do
      within('#testimonials') do
        expect(page).to have_content('40% increase in productivity')
        expect(page).to have_content('best investment')
        expect(page).to have_content('Outstanding support team')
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
        expect(page).to have_content('Simple, Transparent Pricing')
        expect(page).to have_content('No hidden fees, cancel anytime')
      end
    end

    it 'displays all three pricing tiers' do
      within('#pricing') do
        expect(page).to have_content('Starter')
        expect(page).to have_content('Professional')
        expect(page).to have_content('Enterprise')
      end
    end

    it 'displays pricing amounts' do
      within('#pricing') do
        expect(page).to have_content('$19')
        expect(page).to have_content('$49')
        expect(page).to have_content('$99')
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
        expect(page).to have_content('Up to 5 projects')
        expect(page).to have_content('Unlimited projects')
        expect(page).to have_content('Everything in Pro')
        expect(page).to have_content('API access')
        expect(page).to have_content('SLA guarantee')
      end
    end

    it 'displays call-to-action buttons for each plan' do
      within('#pricing') do
        expect(page).to have_link('Get Started', count: 2)
        expect(page).to have_link('Contact Sales')
      end
    end
  end

  describe 'FAQ Section' do
    it 'displays the FAQ section header' do
      within('#faq') do
        expect(page).to have_content('Frequently Asked Questions')
      end
    end

    it 'displays all FAQ questions' do
      within('#faq') do
        expect(page).to have_content('How do I get started with Genesys?')
        expect(page).to have_content('Can I integrate Genesys with my existing tools?')
        expect(page).to have_content('Is my data secure with Genesys?')
        expect(page).to have_content('What happens when my trial ends?')
        expect(page).to have_content('Do you offer refunds?')
      end
    end

    it 'shows the first FAQ answer by default' do
      within('#faq') do
        expect(page).to have_content('Simply sign up for a free trial')
      end
    end
  end

  describe 'CTA Section' do
    it 'displays the call-to-action section' do
      within('.cta-section') do
        expect(page).to have_content('Ready to Get Started?')
        expect(page).to have_content('Join thousands of teams')
        expect(page).to have_link('Start Your Free Trial')
      end
    end
  end

  describe 'Footer' do
    it 'displays the footer brand' do
      within('.landing-footer') do
        expect(page).to have_content('Genesys')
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
        expect(page).to have_content("© #{Date.current.year} Genesys Project")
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
        expect(twitter_link[:href]).to include('Check out Genesys Project')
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
        expect(email_link[:href]).to include('mailto:?subject=Check out Genesys Project')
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
