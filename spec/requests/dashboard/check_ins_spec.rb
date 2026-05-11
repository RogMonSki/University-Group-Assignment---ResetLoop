# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Dashboard::CheckIns' do
  include Devise::Test::IntegrationHelpers

  describe 'POST /dashboard/customer/check_ins' do
    context 'when not logged in' do
      it 'redirects to login page' do
        post dashboard_customer_check_ins_path, params: { check_in: { check_in_type: 'text', title: 'My Title' } }
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as customer' do
      let(:customer) { create(:user, :customer) }

      before do
        create(:charter, :solo, user: customer)
        sign_in customer
      end

      it 'creates a check-in with valid params' do
        expect do
          post dashboard_customer_check_ins_path,
               params: { check_in: { check_in_type: 'text', title: 'My Title', caption: 'Hello world' } }
        end.to change(CheckIn, :count).by(1)
      end

      it 'returns a created status' do
        post dashboard_customer_check_ins_path,
             params: { check_in: { check_in_type: 'text', title: 'My Title', caption: 'Hello world' } }
        expect(response).to have_http_status(:created)
      end

      it 'returns JSON with success true' do
        post dashboard_customer_check_ins_path,
             params: { check_in: { check_in_type: 'text', title: 'My Title', caption: 'Hello world' } }
        json = response.parsed_body
        expect(json['success']).to be true
        expect(json['message']).to eq('Check-in submitted successfully!')
      end

      it 'returns the check-in data in JSON response' do
        post dashboard_customer_check_ins_path,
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
        post dashboard_customer_check_ins_path,
             params: { check_in: { check_in_type: 'text', title: 'My Title', caption: 'Mine' } }
        expect(CheckIn.last.user).to eq(customer)
      end

      it 'creates a check-in without a caption' do
        expect do
          post dashboard_customer_check_ins_path, params: { check_in: { check_in_type: 'text', title: 'My Title' } }
        end.to change(CheckIn, :count).by(1)
      end

      it 'does not create a check-in without a title' do
        expect do
          post dashboard_customer_check_ins_path, params: { check_in: { check_in_type: 'text' } }
        end.not_to change(CheckIn, :count)
      end

      it 'returns unprocessable when title is missing' do
        post dashboard_customer_check_ins_path, params: { check_in: { check_in_type: 'text' } }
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
        post dashboard_customer_check_ins_path, params: {
          check_in: { check_in_type: 'video', title: 'My Video', caption: 'Video check-in', media: video_file }
        }
        expect(response).to have_http_status(:created)
        json = response.parsed_body
        expect(json['check_in']['media_url']).to be_present
      end

      it 'returns media_url as nil when no media attached' do
        post dashboard_customer_check_ins_path,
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

      before do
        create(:charter, :solo, user: customer)
        sign_in customer
      end

      it 'creates a new photo check-in' do
        expect do
          post dashboard_customer_check_ins_path, params: valid_photo_params
        end.to change(CheckIn, :count).by(1)
      end

      context 'when the request is complete' do
        before { post dashboard_customer_check_ins_path, params: valid_photo_params }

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

      before do
        create(:charter, :solo, user: customer)
        sign_in customer
      end

      it 'rejects an invalid media content type' do
        invalid_file = fixture_file_upload(
          Rails.root.join('spec/factories/files/invalid_file.txt'),
          'text/plain'
        )
        post dashboard_customer_check_ins_path, params: {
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
          post dashboard_customer_check_ins_path, params: {
            check_in: { check_in_type: 'video', title: 'My Video', media: invalid_file }
          }
        end.not_to change(CheckIn, :count)
      end
    end

    context 'when tagging goals' do
      let(:customer) { create(:user, :customer) }
      let!(:charter) { create(:charter, :solo, user: customer) }
      let(:first_goal) { create(:goal, owner: charter) }
      let(:second_goal) { create(:goal, owner: charter) }

      before { sign_in customer }

      it 'attaches tagged goals to the check-in' do
        post dashboard_customer_check_ins_path, params: {
          check_in: { check_in_type: 'text', title: 'Tagging goals', goal_ids: [first_goal.id, second_goal.id] }
        }
        expect(response).to have_http_status(:created)
        expect(CheckIn.last.goals).to contain_exactly(first_goal, second_goal)
      end

      it 'marks a tagged goal as complete when complete_goal_ids includes it' do
        post dashboard_customer_check_ins_path, params: {
          check_in: {
            check_in_type: 'text',
            title: 'Completing a goal',
            goal_ids: [first_goal.id],
            complete_goal_ids: [first_goal.id]
          }
        }
        expect(first_goal.reload.status).to be true
      end

      it 'does not mark a goal complete when not in complete_goal_ids' do
        post dashboard_customer_check_ins_path, params: {
          check_in: { check_in_type: 'text', title: 'Tagged only', goal_ids: [first_goal.id] }
        }
        expect(first_goal.reload.status).to be false
      end

      it 'ignores goal_ids that belong to other users' do
        other_charter = create(:charter)
        other_goal = create(:goal, owner: other_charter)
        post dashboard_customer_check_ins_path, params: {
          check_in: { check_in_type: 'text', title: 'Injection attempt', goal_ids: [other_goal.id] }
        }
        expect(response).to have_http_status(:created)
        expect(CheckIn.last.goals).to be_empty
      end

      it 'ignores already-complete goals in goal_ids' do
        complete_goal = create(:goal, :completed, owner: charter)
        post dashboard_customer_check_ins_path, params: {
          check_in: { check_in_type: 'text', title: 'Tagging complete goal', goal_ids: [complete_goal.id] }
        }
        expect(response).to have_http_status(:created)
        expect(CheckIn.last.goals).to be_empty
      end

      it 'succeeds with no goal_ids provided' do
        post dashboard_customer_check_ins_path,
             params: { check_in: { check_in_type: 'text', title: 'No goals' } }
        expect(response).to have_http_status(:created)
        expect(CheckIn.last.goals).to be_empty
      end
    end

    context 'when logged in as manager' do
      let(:manager) { create(:user, :manager) }

      before do
        create(:charter, :solo, user: manager)
        sign_in manager
      end

      it 'allows managers to create check-ins' do
        post dashboard_customer_check_ins_path,
             params: { check_in: { check_in_type: 'text', title: 'Manager Title', caption: 'Manager check-in' } }
        expect(response).to have_http_status(:created)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before do
        create(:charter, :solo, user: admin)
        sign_in admin
      end

      it 'allows admins to create check-ins' do
        post dashboard_customer_check_ins_path,
             params: { check_in: { check_in_type: 'text', title: 'Admin Title', caption: 'Admin check-in' } }
        expect(response).to have_http_status(:created)
      end
    end

    context 'when user has no charters' do
      let(:customer) { create(:user, :customer) }

      before { sign_in customer }

      it 'prevents check-in when user has no charter' do
        post dashboard_customer_check_ins_path,
             params: { check_in: { check_in_type: 'text', title: 'No charter' } }
        expect(response).to have_http_status(:unprocessable_content)
        json = response.parsed_body
        expect(json['success']).to be false
        expect(json['errors']).to include(/charter/)
      end

      it 'allows check-in when user has at least one charter' do
        create(:charter, :solo, user: customer)
        post dashboard_customer_check_ins_path,
             params: { check_in: { check_in_type: 'text', title: 'Has charter' } }
        expect(response).to have_http_status(:created)
      end
    end
  end

  describe 'GET /dashboard/customer/check_ins' do
    let(:customer) { create(:user, :customer) }

    before do
      sign_in customer
      create(:charter, :solo, user: customer)
    end

    it 'returns check-ins as JSON' do
      create_list(:check_in, 3, user: customer, check_in_type: :text)
      get dashboard_customer_check_ins_path
      expect(response).to have_http_status(:ok)
      json = response.parsed_body
      expect(json['check_ins']).to be_an(Array)
      expect(json['check_ins'].length).to eq(3)
    end

    it 'returns has_more when more check-ins exist beyond offset' do
      create_list(:check_in, 25, user: customer, check_in_type: :text)
      get dashboard_customer_check_ins_path, params: { offset: 0 }
      json = response.parsed_body
      expect(json['has_more']).to be true
      expect(json['total']).to eq(25)
      expect(json['check_ins'].length).to eq(20)
    end

    it 'returns has_more false when at the end' do
      create_list(:check_in, 5, user: customer, check_in_type: :text)
      get dashboard_customer_check_ins_path, params: { offset: 5 }
      json = response.parsed_body
      expect(json['has_more']).to be false
      expect(json['check_ins']).to be_empty
    end

    it 'respects offset parameter' do
      old = create(:check_in, user: customer, check_in_type: :text, created_at: 6.days.ago)
      create(:check_in, user: customer, check_in_type: :text, created_at: 1.day.ago)
      get dashboard_customer_check_ins_path, params: { offset: 1 }
      json = response.parsed_body
      expect(json['check_ins'].length).to eq(1)
      expect(json['check_ins'].first['id']).to eq(old.id)
    end

    it 'returns check-in goals in JSON' do
      charter = customer.solo_charter || create(:charter, :solo, user: customer)
      goal = create(:goal, :for_charter, owner: charter)
      check_in = create(:check_in, user: customer, check_in_type: :text)
      check_in.goals << goal
      get dashboard_customer_check_ins_path
      json = response.parsed_body
      ci_json = json['check_ins'].find { |c| c['id'] == check_in.id }
      expect(ci_json['goals'].first['title']).to eq(goal.title)
    end

    it 'excludes flagged check-ins' do
      create(:check_in, user: customer, check_in_type: :text, flagged_for_deletion: true)
      create(:check_in, user: customer, check_in_type: :text)
      get dashboard_customer_check_ins_path
      json = response.parsed_body
      expect(json['check_ins'].length).to eq(1)
    end

    it 'hides check-ins older than the free plan retention period' do
      freeze_time do
        create(:check_in, user: customer, check_in_type: :text, created_at: 8.days.ago)
        fresh = create(:check_in, user: customer, check_in_type: :text, created_at: 6.days.ago)
        get dashboard_customer_check_ins_path
        json = response.parsed_body
        expect(json['check_ins'].length).to eq(1)
        expect(json['check_ins'].first['id']).to eq(fresh.id)
      end
    end

    it 'does not delete check-ins older than the free plan retention period' do
      freeze_time do
        create(:check_in, user: customer, check_in_type: :text, created_at: 8.days.ago)
        get dashboard_customer_check_ins_path
        expect(CheckIn.where(user: customer).count).to eq(1)
      end
    end

    it 'shows check-ins within the professional plan retention period' do
      freeze_time do
        customer.user_subscriptions.update!(plan_name: :professional)
        old = create(:check_in, user: customer, check_in_type: :text, created_at: 30.days.ago)
        get dashboard_customer_check_ins_path
        json = response.parsed_body
        expect(json['check_ins'].length).to eq(1)
        expect(json['check_ins'].first['id']).to eq(old.id)
      end
    end

    it 'hides check-ins older than the professional plan retention period' do
      freeze_time do
        customer.user_subscriptions.update!(plan_name: :professional)
        create(:check_in, user: customer, check_in_type: :text, created_at: 91.days.ago)
        get dashboard_customer_check_ins_path
        json = response.parsed_body
        expect(json['check_ins']).to be_empty
      end
    end
  end

  describe 'PATCH /dashboard/customer/check_ins/:id/flag' do
    let(:customer) { create(:user, :customer) }
    let(:check_in) { create(:check_in, user: customer) }

    context 'when not logged in' do
      it 'redirects to login page' do
        patch flag_dashboard_customer_check_in_path(check_in)
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'flags an unflagged check-in for deletion' do
        patch flag_dashboard_customer_check_in_path(check_in)
        expect(check_in.reload.flagged_for_deletion).to be true
      end

      it 'restores a flagged check-in' do
        check_in.update!(flagged_for_deletion: true)
        patch flag_dashboard_customer_check_in_path(check_in)
        expect(check_in.reload.flagged_for_deletion).to be false
      end

      it 'redirects after flagging' do
        patch flag_dashboard_customer_check_in_path(check_in)
        expect(response).to have_http_status(:redirect)
      end

      it 'flags a check-in that has completed goals' do
        goal = create(:goal, :for_charter, :completed)
        check_in.goals << goal

        patch flag_dashboard_customer_check_in_path(check_in)
        expect(check_in.reload.flagged_for_deletion).to be true
      end

      it 'sends a deletion email when flagging an unflagged check-in' do
        ActiveJob::Base.queue_adapter = :test
        expect do
          patch flag_dashboard_customer_check_in_path(check_in)
        end.to have_enqueued_email(CheckInMailer, :deletion_notice).with(check_in)
      end

      it 'enqueues PurgeFlaggedCheckInsJob with a 24-hour delay when flagging' do
        ActiveJob::Base.queue_adapter = :test
        freeze_time do
          expect do
            patch flag_dashboard_customer_check_in_path(check_in)
          end.to have_enqueued_job(PurgeFlaggedCheckInsJob)
            .with(check_in.id)
            .at(24.hours.from_now)
        end
      end

      it 'does not send an email when restoring a flagged check-in' do
        ActiveJob::Base.queue_adapter = :test
        check_in.update!(flagged_for_deletion: true)
        expect do
          patch flag_dashboard_customer_check_in_path(check_in)
        end.not_to have_enqueued_email(CheckInMailer, :deletion_notice)
      end

      it 'does not enqueue PurgeFlaggedCheckInsJob when restoring a flagged check-in' do
        ActiveJob::Base.queue_adapter = :test
        check_in.update!(flagged_for_deletion: true)
        expect do
          patch flag_dashboard_customer_check_in_path(check_in)
        end.not_to have_enqueued_job(PurgeFlaggedCheckInsJob)
      end
    end

    context 'when logged in as a non-admin customer' do
      before { sign_in customer }

      it 'redirects to root with an access denied notice' do
        patch flag_dashboard_customer_check_in_path(check_in)
        expect(response).to redirect_to(root_path)
      end

      it 'does not change the flagged_for_deletion status' do
        expect do
          patch flag_dashboard_customer_check_in_path(check_in)
        end.not_to(change { check_in.reload.flagged_for_deletion })
      end
    end
  end

  describe 'POST /dashboard/customer/check_ins/:id/report' do
    let(:author) { create(:user, :customer) }
    let(:reporter) { create(:user, :customer) }
    let(:check_in) { create(:check_in, user: author) }

    context 'when not logged in' do
      it 'redirects to login page' do
        post report_dashboard_customer_check_in_path(check_in)
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in' do
      before { sign_in reporter }

      it 'increments the reports_count' do
        expect { post report_dashboard_customer_check_in_path(check_in) }
          .to change { check_in.reload.reports_count }.by(1)
      end

      it 'redirects back after reporting' do
        post report_dashboard_customer_check_in_path(check_in)
        expect(response).to have_http_status(:redirect)
      end

      it 'prevents the same user from reporting multiple times' do
        post report_dashboard_customer_check_in_path(check_in)
        post report_dashboard_customer_check_in_path(check_in)
        expect(check_in.reload.reports_count).to eq(1)
      end

      it 'allows different users to report the same check-in' do
        other_reporter = create(:user, :customer)
        post report_dashboard_customer_check_in_path(check_in)
        sign_in other_reporter
        post report_dashboard_customer_check_in_path(check_in)
        expect(check_in.reload.reports_count).to eq(2)
      end
    end
  end

  describe 'PATCH /dashboard/customer/check_ins/:id/clear_reports' do
    let(:customer) { create(:user, :customer) }
    let(:check_in) { create(:check_in, user: customer, reports_count: 5) }

    context 'when not logged in' do
      it 'redirects to login page' do
        patch clear_reports_dashboard_customer_check_in_path(check_in)
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when logged in as admin' do
      let(:admin) { create(:user, :admin) }

      before { sign_in admin }

      it 'resets reports_count to zero' do
        patch clear_reports_dashboard_customer_check_in_path(check_in)
        expect(check_in.reload.reports_count).to eq(0)
      end

      it 'redirects after clearing' do
        patch clear_reports_dashboard_customer_check_in_path(check_in)
        expect(response).to have_http_status(:redirect)
      end
    end

    context 'when logged in as a non-admin customer' do
      before { sign_in customer }

      it 'redirects to root with an access denied notice' do
        patch clear_reports_dashboard_customer_check_in_path(check_in)
        expect(response).to redirect_to(root_path)
      end

      it 'does not change the reports_count' do
        expect do
          patch clear_reports_dashboard_customer_check_in_path(check_in)
        end.not_to(change { check_in.reload.reports_count })
      end
    end
  end
end
