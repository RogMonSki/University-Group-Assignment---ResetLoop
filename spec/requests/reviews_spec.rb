require 'rails_helper'

RSpec.describe 'Reviews', type: :request do
  include Devise::Test::IntegrationHelpers

  let(:customer) { create(:user, :customer) }
  let(:admin) { create(:user, :admin) }
  let(:manager) { create(:user, :manager) }

  let!(:review) do
    Review.create!(
      user: customer,
      name: 'Test User',
      review_title: 'Great Product',
      review: 'This is a fantastic product that I love using every day.',
      rating: 5,
      visibility: true,
      priority: 0
    )
  end

  describe 'GET /reviews' do
    before do
      # Create additional reviews
      3.times do |i|
        Review.create!(
          user: customer,
          name: "User #{i}",
          review_title: "Review #{i}",
          review: "This is review number #{i}",
          rating: 4,
          visibility: true,
          priority: 0
        )
      end
    end

    it 'responds to turbo_stream format' do
      get reviews_path, headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
      expect(response).to have_http_status(:success)
    end

    it 'loads reviews with pagination offset' do
      get reviews_path, params: { offset: 2 }, headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
      expect(response).to have_http_status(:success)
    end
  end

  describe 'PATCH /reviews/:id/increment_views' do
    it 'increments the view count' do
      expect {
        patch increment_views_review_path(review)
        review.reload
      }.to change { review.views }.by(1)
    end

    it 'returns no content status' do
      patch increment_views_review_path(review)
      expect(response).to have_http_status(:no_content)
    end
  end

  describe 'POST /reviews/:id' do
    context 'when not logged in' do
      it 'redirects to login' do
        post review_path(review), params: { review: { name: 'Test', review_title: 'Title', review: 'Content', rating: 5 } }
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      before { sign_in customer }

      context 'with valid params' do
        let(:valid_params) do
          {
            review: {
              name: 'New Reviewer',
              review_title: 'Excellent Service',
              review: 'The service exceeded my expectations in every way.',
              rating: 5
            }
          }
        end

        it 'creates a new review' do
          expect {
            post review_path(review), params: valid_params
          }.to change(Review, :count).by(1)
        end

        it 'redirects to root with success notice' do
          post review_path(review), params: valid_params
          expect(response).to redirect_to(root_path)
          follow_redirect!
          expect(response.body).to include('submitted for moderation')
        end

        it 'associates the review with the current user' do
          post review_path(review), params: valid_params
          expect(Review.last.user).to eq(customer)
        end
      end

      context 'with invalid params that cause save to fail' do
        it 'redirects to root with error alert' do
          allow_any_instance_of(Review).to receive(:save).and_return(false)
          post review_path(review), params: { review: { name: 'Test', review_title: 'Title', review: 'Content', rating: 5 } }
          expect(response).to redirect_to(root_path)
        end
      end
    end
  end

  describe 'PATCH /reviews/:id/toggle_visibility' do
    context 'when not logged in' do
      it 'redirects to login' do
        patch toggle_visibility_review_path(review)
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      before { sign_in customer }

      it 'returns forbidden status' do
        patch toggle_visibility_review_path(review)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context 'when logged in as manager' do
      before { sign_in manager }

      it 'returns forbidden status' do
        patch toggle_visibility_review_path(review)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context 'when logged in as admin' do
      before { sign_in admin }

      it 'toggles visibility from true to false' do
        expect(review.visibility).to be true
        patch toggle_visibility_review_path(review)
        expect(response).to have_http_status(:success)
        review.reload
        expect(review.visibility).to be false
      end

      it 'toggles visibility from false to true' do
        review.update!(visibility: false)
        patch toggle_visibility_review_path(review)
        expect(response).to have_http_status(:success)
        review.reload
        expect(review.visibility).to be true
      end

      it 'returns JSON with visibility status' do
        patch toggle_visibility_review_path(review)
        json = JSON.parse(response.body)
        expect(json).to include('visibility', 'status_text', 'button_text')
      end
    end
  end

  describe 'PATCH /reviews/:id/update_priority' do
    context 'when not logged in' do
      it 'returns forbidden status (authorize_admin runs before authenticate)' do
        patch update_priority_review_path(review), params: { priority: 1 }
        expect(response).to have_http_status(:forbidden)
      end
    end

    context 'when logged in as customer' do
      before { sign_in customer }

      it 'returns forbidden status' do
        patch update_priority_review_path(review), params: { priority: 1 }
        expect(response).to have_http_status(:forbidden)
      end
    end

    context 'when logged in as admin' do
      before { sign_in admin }

      it 'updates priority successfully' do
        patch update_priority_review_path(review), params: { priority: 1 }
        expect(response).to have_http_status(:success)
        json = JSON.parse(response.body)
        expect(json['success']).to be true
        expect(json['priority']).to eq(1)
      end

      it 'rejects invalid priority (negative)' do
        patch update_priority_review_path(review), params: { priority: -1 }
        json = JSON.parse(response.body)
        expect(json['success']).to be false
        expect(json['error']).to include('between 0 and 3')
      end

      it 'rejects invalid priority (too high)' do
        patch update_priority_review_path(review), params: { priority: 4 }
        json = JSON.parse(response.body)
        expect(json['success']).to be false
        expect(json['error']).to include('between 0 and 3')
      end

      context 'when 3 featured reviews already exist' do
        before do
          3.times do |i|
            Review.create!(
              user: customer,
              name: "Featured User #{i}",
              review_title: "Featured Review #{i}",
              review: "This is featured review #{i}",
              rating: 5,
              visibility: true,
              priority: i + 1
            )
          end
        end

        it 'rejects adding another featured review' do
          patch update_priority_review_path(review), params: { priority: 1 }
          json = JSON.parse(response.body)
          expect(json['success']).to be false
          expect(json['error']).to include('Maximum 3 featured reviews')
        end

        it 'allows updating an already featured review' do
          featured_review = Review.where('priority > 0').first
          patch update_priority_review_path(featured_review), params: { priority: 2 }
          json = JSON.parse(response.body)
          expect(json['success']).to be true
        end

        it 'allows removing a review from featured' do
          featured_review = Review.where('priority > 0').first
          patch update_priority_review_path(featured_review), params: { priority: 0 }
          json = JSON.parse(response.body)
          expect(json['success']).to be true
          expect(json['priority']).to eq(0)
        end
      end
    end
  end
end
