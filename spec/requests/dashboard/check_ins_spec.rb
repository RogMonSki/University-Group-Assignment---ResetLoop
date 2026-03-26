# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Dashboard::CheckIns' do
  include Devise::Test::IntegrationHelpers

  describe 'POST /dashboard/check_ins' do
    context 'when not logged in' do
      it 'redirects to login page' do
        post dashboard_check_ins_path, params: { check_in: { check_in_type: 'text', title: 'My Title' } }
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'creates a check-in with valid params' do
        expect do
          post dashboard_check_ins_path,
               params: { check_in: { check_in_type: 'text', title: 'My Title', caption: 'Hello world' } }
        end.to change(CheckIn, :count).by(1)
      end

      it 'returns a created status' do
        post dashboard_check_ins_path,
             params: { check_in: { check_in_type: 'text', title: 'My Title', caption: 'Hello world' } }
        expect(response).to have_http_status(:created)
      end

      it 'returns JSON with success true' do
        post dashboard_check_ins_path,
             params: { check_in: { check_in_type: 'text', title: 'My Title', caption: 'Hello world' } }
        json = response.parsed_body
        expect(json['success']).to be true
        expect(json['message']).to eq('Check-in submitted successfully!')
      end

      it 'returns the check-in data in JSON response' do
        post dashboard_check_ins_path,
             params: { check_in: { check_in_type: 'video', title: 'Video Title', caption: 'My video' } }
        json = response.parsed_body
        check_in = json['check_in']
        expect(check_in['id']).to be_present
        expect(check_in['check_in_type']).to eq('video')
        expect(check_in['title']).to eq('Video Title')
        expect(check_in['caption']).to eq('My video')
        expect(check_in['created_at']).to be_present
      end

      it 'associates the check-in with the current user' do
        post dashboard_check_ins_path,
             params: { check_in: { check_in_type: 'text', title: 'My Title', caption: 'Mine' } }
        expect(CheckIn.last.user).to eq(customer)
      end

      it 'creates a check-in without a caption' do
        expect do
          post dashboard_check_ins_path, params: { check_in: { check_in_type: 'text', title: 'My Title' } }
        end.to change(CheckIn, :count).by(1)
      end

      it 'does not create a check-in without a title' do
        expect do
          post dashboard_check_ins_path, params: { check_in: { check_in_type: 'text' } }
        end.not_to change(CheckIn, :count)
      end

      it 'returns unprocessable when title is missing' do
        post dashboard_check_ins_path, params: { check_in: { check_in_type: 'text' } }
        expect(response).to have_http_status(:unprocessable_content)
        json = response.parsed_body
        expect(json['success']).to be false
        expect(json['errors']).to be_present
      end

      it 'creates a check-in with media attached' do
        video_file = fixture_file_upload(
          Rails.root.join('spec/factories/files/sample_video.mp4'),
          'video/mp4'
        )
        post dashboard_check_ins_path, params: {
          check_in: { check_in_type: 'video', title: 'My Video', caption: 'Video check-in', media: video_file }
        }
        expect(response).to have_http_status(:created)
        json = response.parsed_body
        expect(json['check_in']['media_url']).to be_present
      end

      it 'returns media_url as nil when no media attached' do
        post dashboard_check_ins_path,
             params: { check_in: { check_in_type: 'text', title: 'My Title', caption: 'No media' } }
        json = response.parsed_body
        expect(json['check_in']['media_url']).to be_nil
      end
    end

    context 'with valid photo parameters' do
      let(:customer) { create(:user, :customer) }
      let(:photo_file) do
        fixture_file_upload(
          Rails.root.join('spec/factories/files/test_image.jpg'),
          'image/jpeg'
        )
      end
      let(:valid_photo_params) do
        {
          check_in: {
            check_in_type: 'photo',
            title: 'My Photo',
            media: photo_file,
            caption: 'Here is my photo update!'
          }
        }
      end

      before { sign_in customer }

      it 'creates a new photo check-in' do
        expect do
          post dashboard_check_ins_path, params: valid_photo_params
        end.to change(CheckIn, :count).by(1)
      end

      context 'when the request is complete' do
        before { post dashboard_check_ins_path, params: valid_photo_params }

        it 'returns a successful status' do
          expect(response).to have_http_status(:created)
          expect(response.parsed_body['success']).to be true
        end

        it 'saves the correct attributes to the database' do
          created_check_in = CheckIn.last
          expect(created_check_in.photo?).to be true
          expect(created_check_in.title).to eq('My Photo')
          expect(created_check_in.media).to be_attached
          expect(created_check_in.caption).to eq('Here is my photo update!')
        end
      end
    end

    context 'with invalid params' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'rejects an invalid media content type' do
        invalid_file = fixture_file_upload(
          Rails.root.join('spec/factories/files/invalid_file.txt'),
          'text/plain'
        )
        post dashboard_check_ins_path, params: {
          check_in: { check_in_type: 'video', title: 'My Video', media: invalid_file }
        }
        expect(response).to have_http_status(:unprocessable_content)
        json = response.parsed_body
        expect(json['success']).to be false
        expect(json['errors']).to be_present
      end

      it 'does not create a check-in with invalid media' do
        invalid_file = fixture_file_upload(
          Rails.root.join('spec/factories/files/invalid_file.txt'),
          'text/plain'
        )
        expect do
          post dashboard_check_ins_path, params: {
            check_in: { check_in_type: 'video', title: 'My Video', media: invalid_file }
          }
        end.not_to change(CheckIn, :count)
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before { sign_in manager }

      it 'allows managers to create check-ins' do
        post dashboard_check_ins_path,
             params: { check_in: { check_in_type: 'text', title: 'Manager Title', caption: 'Manager check-in' } }
        expect(response).to have_http_status(:created)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'allows admins to create check-ins' do
        post dashboard_check_ins_path,
             params: { check_in: { check_in_type: 'text', title: 'Admin Title', caption: 'Admin check-in' } }
        expect(response).to have_http_status(:created)
      end
    end
  end
end
