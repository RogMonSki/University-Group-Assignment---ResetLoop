# frozen_string_literal: true

# == Schema Information
#
# Table name: faq
#
#  id       :bigint           not null, primary key
#  answer   :text             default("")
#  clicks   :integer          default(0)
#  email    :string           not null
#  question :text             not null
#  visible  :boolean          default(TRUE)
#
require 'rails_helper'

RSpec.describe Content::Faq do
  describe 'validations' do
    it 'is valid with email and question' do
      faq = build(:faq, email: 'test@example.com', question: 'How does this work?')
      expect(faq).to be_valid
    end

    it 'is invalid without an email' do
      faq = build(:faq, question: 'How does this work?', email: nil)
      expect(faq).not_to be_valid
    end

    it 'is invalid without a question' do
      faq = build(:faq, email: 'test@example.com', question: nil)
      expect(faq).not_to be_valid
    end
  end

  describe 'default values' do
    let(:faq) { create(:faq, email: 'test@example.com', question: 'Test question', visible: true) }

    it 'sets clicks to 0 by default' do
      expect(faq.clicks).to eq(0)
    end

    it 'sets answer to empty string by default' do
      expect(faq.answer).to eq('')
    end
  end

  describe '#increment!' do
    it 'increments the clicks counter by 1' do
      faq = create(:faq, email: 'test@example.com', question: 'Test question', clicks: 5)
      faq.increment!(:clicks)
      expect(faq.clicks).to eq(6)
    end

    it 'persists the incremented value to the database' do
      faq = create(:faq, email: 'test@example.com', question: 'Test question', clicks: 0)
      faq.increment!(:clicks)
      expect(faq.reload.clicks).to eq(1)
    end
  end

  describe 'scopes and queries' do
    let!(:visible_faq) { create(:faq, email: 'a@a.com', question: 'Visible', visible: true) }
    let!(:hidden_faq)  { create(:faq, email: 'b@b.com', question: 'Hidden', visible: false) }

    it 'returns only visible FAQs' do
      expect(described_class.where(visible: true)).to include(visible_faq)
      expect(described_class.where(visible: true)).not_to include(hidden_faq)
    end

    it 'returns only hidden FAQs' do
      expect(described_class.where(visible: false)).to include(hidden_faq)
      expect(described_class.where(visible: false)).not_to include(visible_faq)
    end
  end
end
