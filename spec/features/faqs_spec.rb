# frozen_string_literal: true

require 'rails_helper'

RSpec.feature 'Managing FAQs', type: :feature, js: true do
  let(:admin) { create(:user, :admin) }

  before do
    login_as(admin, scope: :user)
    visit dashboard_admin_path
  end

  scenario 'Admin publishes a pending FAQ' do
    faq = create(:faq, question: 'How do I get started?', visible: false)

    visit dashboard_admin_path

    within("#faq_#{faq.id}") do
      expect(page).to have_content('How do I get started?')
      click_on 'Publish'
    end

    expect(page).to have_content('FAQ published')

    click_on 'Published'
    expect(page).to have_content('How do I get started?')
  end

  scenario 'Admin adds an answer to a FAQ' do
    faq = create(:faq, question: 'What is ResetLoop?', answer: '', visible: false)

    visit dashboard_admin_path

    within("#faq_#{faq.id}") do
      fill_in 'Answer', with: 'ResetLoop is a habit tracking app.'
      click_on 'Save Changes'
    end

    expect(page).to have_content('FAQ updated successfully')

    faq.reload
    expect(faq.answer).to eq('ResetLoop is a habit tracking app.')
  end

  scenario 'Admin unpublishes a FAQ' do
    faq = create(:faq, question: 'Is this free?', visible: true)

    visit dashboard_admin_path

    click_on 'Published'

    within("#faq_#{faq.id}") do
      click_on 'Unpublish'
    end

    expect(page).to have_content('FAQ unpublished')
    expect(page).to have_content('Pending')
    expect(page).to have_content('Is this free?')
  end
end

RSpec.feature 'Public FAQ Submission', type: :feature, js: true do
  scenario 'User submits a question' do
    visit root_path

    fill_in 'Email', with: 'user@example.com'
    fill_in 'Question', with: 'How does the reset mechanic work?'
    click_on 'Submit Question'

    expect(page).to have_content('Your question has been submitted for review')

    faq = Faq.last
    expect(faq.email).to eq('user@example.com')
    expect(faq.question).to eq('How does the reset mechanic work?')
    expect(faq.visible).to eq(false)
  end
end
