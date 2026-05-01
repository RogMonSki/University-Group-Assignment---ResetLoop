# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'Pricing interest tracking', :js do
  scenario 'user clicks the Free plan CTA' do
    visit root_path

    expect do
      within('.pricing-card', text: 'Free') do
        click_button 'Get Started'
      end
    end.to change(Analytics::PricingInterest, :count).by(1)

    expect(Analytics::PricingInterest.last.plan).to eq('free')
  end

  scenario 'user clicks the Professional plan CTA' do
    visit root_path

    expect do
      within('.pricing-card', text: 'Professional') do
        click_button 'Get Started'
      end
    end.to change(Analytics::PricingInterest, :count).by(1)

    expect(Analytics::PricingInterest.last.plan).to eq('professional')
  end

  scenario 'user clicks the Enterprise plan CTA' do
    visit root_path

    expect do
      within('.pricing-card', text: 'Enterprise') do
        click_button 'Contact Sales'
      end
    end.to change(Analytics::PricingInterest, :count).by(1)

    expect(Analytics::PricingInterest.last.plan).to eq('enterprise')
  end
end
