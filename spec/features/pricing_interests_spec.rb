# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'Pricing interest tracking' do
  scenario 'user clicks the Free plan CTA' do
    visit root_path

    expect do
      within('.pricing-card', text: 'Free') do
        click_button 'Get Started'
      end
    end.to change { Analytics::PricingInterest.where(plan: 'free').count }.by(1)
  end

  scenario 'user clicks the Professional plan CTA' do
    visit root_path

    expect do
      within('.pricing-card', text: 'Professional') do
        click_button 'Get Started'
      end
    end.to change { Analytics::PricingInterest.where(plan: 'professional').count }.by(1)
  end

  scenario 'user clicks the Enterprise plan CTA' do
    visit root_path

    expect do
      within('.pricing-card', text: 'Enterprise') do
        click_button 'Get Started'
      end
    end.to change { Analytics::PricingInterest.where(plan: 'enterprise').count }.by(1)
  end
end
