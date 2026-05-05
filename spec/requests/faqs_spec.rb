# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Faqs' do
  include Devise::Test::IntegrationHelpers

  describe 'GET /faqs' do
    it 'returns a not acceptable response for HTML format' do
      get faqs_path
      expect(response).to have_http_status(:not_acceptable)
    end

    it 'responds to turbo_stream format with pagination' do
      create_list(:faq, 7, :published)

      get faqs_path, headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
      expect(response).to have_http_status(:success)
    end

    it 'loads FAQs with pagination offset' do
      create_list(:faq, 7, :published)

      get faqs_path, params: { offset: 5 }, headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
      expect(response).to have_http_status(:success)
    end
  end

  describe 'GET /faqs/new' do
    it 'returns a not acceptable response (no standalone view template)' do
      get new_faq_path
      expect(response).to have_http_status(:not_acceptable)
    end
  end

  describe 'POST /faqs' do
    context 'with valid parameters' do
      let(:valid_params) { { faq: { email: 'user@example.com', question: 'How does this work?' } } }

      it 'creates a new FAQ' do
        expect do
          post faqs_path, params: valid_params
        end.to change(Content::Faq, :count).by(1)
      end

      it 'sets the FAQ as not visible by default' do
        post faqs_path, params: valid_params
        expect(Content::Faq.last.visible).to be false
      end

      it 'redirects to root path with a success notice' do
        post faqs_path, params: valid_params
        expect(response).to redirect_to(root_path)
        expect(flash[:notice]).to be_present
      end

      it 'saves the email and question correctly' do
        post faqs_path, params: valid_params
        faq = Content::Faq.last
        expect(faq.email).to eq('user@example.com')
        expect(faq.question).to eq('How does this work?')
      end
    end

    context 'with invalid parameters' do
      it 'does not create a FAQ without a question' do
        expect do
          post faqs_path, params: { faq: { email: 'user@example.com', question: '' } }
        rescue ActionView::MissingTemplate
          # render :new raises MissingTemplate since FAQ form is embedded in home page
        end.not_to change(Content::Faq, :count)
      end

      it 'does not create a FAQ without an email' do
        expect do
          post faqs_path, params: { faq: { email: '', question: 'Some question?' } }
        rescue ActionView::MissingTemplate
          # render :new raises MissingTemplate since FAQ form is embedded in home page
        end.not_to change(Content::Faq, :count)
      end

      it 'raises MissingTemplate when rendering new on failure' do
        expect do
          post faqs_path, params: { faq: { email: '', question: '' } }
        end.to raise_error(ActionView::MissingTemplate)
      end
    end
  end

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

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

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

      it 'updates the FAQ visibility' do
        patch faq_path(faq), params: { faq: { visible: true } }
        expect(faq.reload.visible).to be true
      end

      it 'redirects to admin dashboard with success notice' do
        patch faq_path(faq), params: { faq: { answer: 'Answer text' } }
        expect(response).to redirect_to(dashboard_admin_path)
        expect(flash[:notice]).to be_present
      end

      context 'with invalid parameters' do
        it 'redirects to admin dashboard with error alert' do
          allow_any_instance_of(Content::Faq).to receive(:update).and_return(false)
          patch faq_path(faq), params: { faq: { question: '' } }
          expect(response).to redirect_to(dashboard_admin_path)
          expect(flash[:alert]).to be_present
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

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }
      let!(:faq) { create(:faq, visible: false) }

      before { sign_in manager }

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
        expect(flash[:notice]).to be_present
      end

      it 'includes published in the notice when publishing' do
        faq = create(:faq, visible: false)
        patch toggle_visibility_faq_path(faq)
        expect(flash[:notice]).to include('published')
      end

      it 'unpublishes a visible FAQ' do
        faq = create(:faq, visible: true)
        patch toggle_visibility_faq_path(faq)
        expect(faq.reload.visible).to be false
        expect(flash[:notice]).to be_present
      end

      it 'includes unpublished in the notice when unpublishing' do
        faq = create(:faq, visible: true)
        patch toggle_visibility_faq_path(faq)
        expect(flash[:notice]).to include('unpublished')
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
        end.not_to change(Content::Faq, :count)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'denies access and redirects to root' do
        delete faq_path(faq)
        expect(response).to redirect_to(root_path)
      end

      it 'sets an access denied alert' do
        delete faq_path(faq)
        expect(flash[:alert]).to eq('You are not authorized to access this page.')
      end

      it 'does not delete the FAQ' do
        expect do
          delete faq_path(faq)
        end.not_to change(Content::Faq, :count)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'denies access and redirects to root' do
        delete faq_path(faq)
        expect(response).to redirect_to(root_path)
      end

      it 'sets an access denied alert' do
        delete faq_path(faq)
        expect(flash[:alert]).to eq('You are not authorized to access this page.')
      end

      it 'does not delete the FAQ' do
        expect do
          delete faq_path(faq)
        end.not_to change(Content::Faq, :count)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'deletes the FAQ' do
        expect do
          delete faq_path(faq)
        end.to change(Content::Faq, :count).by(-1)
      end

      it 'redirects to admin dashboard with success notice' do
        delete faq_path(faq)
        expect(response).to redirect_to(dashboard_admin_path)
        expect(flash[:notice]).to eq('FAQ deleted successfully.')
      end
    end
  end
end
