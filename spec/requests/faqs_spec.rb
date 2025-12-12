# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Faqs', type: :request do
  include Devise::Test::IntegrationHelpers

  describe 'POST /faqs/:id/increment_click' do
    let!(:faq) { create(:faq, clicks: 5) }

    it 'increments the FAQ click count' do
      expect do
        post increment_click_faq_path(faq)
      end.to change { faq.reload.clicks }.from(5).to(6)
    end

    it 'returns ok status' do
      post increment_click_faq_path(faq)
      expect(response).to have_http_status(:ok)
    end
  end

  describe 'PATCH /faqs/:id' do
    let!(:faq) { create(:faq, question: 'Original question?', answer: '') }

    context 'when not logged in' do
      it 'redirects to login page' do
        patch faq_path(faq), params: { faq: { answer: 'New answer' } }
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'denies access and redirects to root' do
        patch faq_path(faq), params: { faq: { answer: 'New answer' } }
        expect(response).to redirect_to(root_path)
      end

      it 'does not update the FAQ' do
        patch faq_path(faq), params: { faq: { answer: 'New answer' } }
        expect(faq.reload.answer).to eq('')
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'updates the FAQ answer' do
        patch faq_path(faq), params: { faq: { answer: 'This is the answer.' } }
        expect(faq.reload.answer).to eq('This is the answer.')
      end

      it 'updates the FAQ question' do
        patch faq_path(faq), params: { faq: { question: 'Updated question?' } }
        expect(faq.reload.question).to eq('Updated question?')
      end

      it 'redirects to admin dashboard with success notice' do
        patch faq_path(faq), params: { faq: { answer: 'Answer text' } }
        expect(response).to redirect_to(dashboard_admin_path)
        expect(flash[:notice]).to eq('FAQ updated successfully.')
      end

      context 'with invalid parameters' do
        it 'redirects to admin dashboard with error alert' do
          allow_any_instance_of(Faq).to receive(:update).and_return(false)
          patch faq_path(faq), params: { faq: { question: '' } }
          expect(response).to redirect_to(dashboard_admin_path)
          expect(flash[:alert]).to eq('Error updating FAQ.')
        end
      end
    end
  end

  describe 'PATCH /faqs/:id/toggle_visibility' do
    context 'when not logged in' do
      let!(:faq) { create(:faq, visible: false) }

      it 'redirects to login page' do
        patch toggle_visibility_faq_path(faq)
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }
      let!(:faq) { create(:faq, visible: false) }

      before { sign_in customer }

      it 'denies access and redirects to root' do
        patch toggle_visibility_faq_path(faq)
        expect(response).to redirect_to(root_path)
      end

      it 'does not toggle the FAQ visibility' do
        patch toggle_visibility_faq_path(faq)
        expect(faq.reload.visible).to be false
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'publishes a hidden FAQ' do
        faq = create(:faq, visible: false)
        patch toggle_visibility_faq_path(faq)
        expect(faq.reload.visible).to be true
        expect(flash[:notice]).to eq('FAQ published.')
      end

      it 'unpublishes a visible FAQ' do
        faq = create(:faq, visible: true)
        patch toggle_visibility_faq_path(faq)
        expect(faq.reload.visible).to be false
        expect(flash[:notice]).to eq('FAQ unpublished.')
      end

      it 'redirects to admin dashboard' do
        faq = create(:faq, visible: false)
        patch toggle_visibility_faq_path(faq)
        expect(response).to redirect_to(dashboard_admin_path)
      end
    end
  end

  describe 'DELETE /faqs/:id' do
    let!(:faq) { create(:faq) }

    context 'when not logged in' do
      it 'redirects to login page' do
        delete faq_path(faq)
        expect(response).to redirect_to(new_user_session_path)
      end

      it 'does not delete the FAQ' do
        expect do
          delete faq_path(faq)
        end.not_to change(Faq, :count)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'denies access and redirects to root' do
        delete faq_path(faq)
        expect(response).to redirect_to(root_path)
      end

      it 'does not delete the FAQ' do
        expect do
          delete faq_path(faq)
        end.not_to change(Faq, :count)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'denies access and redirects to root' do
        delete faq_path(faq)
        expect(response).to redirect_to(root_path)
      end

      it 'does not delete the FAQ' do
        expect do
          delete faq_path(faq)
        end.not_to change(Faq, :count)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'deletes the FAQ' do
        expect do
          delete faq_path(faq)
        end.to change(Faq, :count).by(-1)
      end

      it 'redirects to admin dashboard with success notice' do
        delete faq_path(faq)
        expect(response).to redirect_to(dashboard_admin_path)
        expect(flash[:notice]).to eq('FAQ deleted successfully.')
      end
    end
  end
end
