# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'Managing FAQs' do
  let(:admin) { create(:user, :admin) }

  before do
    login_as(admin, scope: :user)
    visit dashboard_admin_path
  end

  scenario 'Admin publishes a pending FAQ' do
    faq = create(:faq, question: 'How do I get started?', visible: false)

    visit dashboard_admin_path
    find('[data-testid="accordion-summary-content"]').click

    within("[data-testid='faq-card'][data-faq-id='#{faq.id}']") do
      expect(page).to have_content('How do I get started?')
      find('[data-testid="publish-faq-btn"]').click
    end

    expect(page).to have_css('[data-testid="flash-notice"]')

    find('[data-testid="accordion-summary-content"]').click
    click_on 'Published'
    expect(page).to have_content('How do I get started?')
  end

  scenario 'Admin adds an answer to a FAQ' do
    faq = create(:faq, question: 'What is ResetLoop?', answer: '', visible: false)

    visit dashboard_admin_path
    find('[data-testid="accordion-summary-content"]').click

    within("[data-testid='faq-card'][data-faq-id='#{faq.id}']") do
      fill_in 'Answer', with: 'ResetLoop is a habit tracking app.'
      find('[data-testid="save-faq-btn"]').click
    end

    expect(page).to have_css('[data-testid="flash-notice"]')

    faq.reload
    expect(faq.answer).to eq('ResetLoop is a habit tracking app.')
  end

  scenario 'Admin unpublishes a FAQ' do
    faq = create(:faq, question: 'Is this free?', visible: true)

    visit dashboard_admin_path
    find('[data-testid="accordion-summary-content"]').click
    click_on 'Published'

    within("[data-testid='faq-card'][data-faq-id='#{faq.id}']") do
      find('[data-testid="unpublish-faq-btn"]').click
    end

    expect(page).to have_css('[data-testid="flash-notice"]')
    expect(page).to have_content('Pending')
    expect(page).to have_content('Is this free?')
  end
end

RSpec.feature 'Public FAQ Submission' do
  scenario 'User submits a question' do
    visit root_path

    fill_in 'Email', with: 'user@example.com'
    fill_in 'Question', with: 'How does the reset mechanic work?'

    expect do
      click_on 'Submit Question'
    end.to change { Content::Faq.where(email: 'user@example.com').count }.by(1)

    expect(page).to have_css('[data-testid="flash-notice"]')

    faq = Content::Faq.find_by(email: 'user@example.com', question: 'How does the reset mechanic work?')
    expect(faq).to be_present
    expect(faq.visible).to be(false)
  end
end
