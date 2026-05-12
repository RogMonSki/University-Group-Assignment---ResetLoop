# frozen_string_literal: true

module Dashboard
  module Customer
    # Handles creation and admin management of user check-ins (video, text, photo, voice).
    # rubocop:disable Metrics/ClassLength
    class CheckInsController < ApplicationController
      before_action :authenticate_user!

      def index
        authorize! :read, current_user.check_ins.build
        offset = params.fetch(:offset, 0).to_i
        @check_ins = fetch_check_ins(offset)
        total = fetch_check_ins_total

        render json: {
          check_ins: @check_ins.map { |ci| check_in_json(ci) },
          has_more: (offset + 20) < total,
          total: total
        }
      end

      def flag
        @check_in = CheckIn.find(params.expect(:id))
        authorize! :flag, @check_in

        toggle_flagged_status
        enqueue_deletion_workflow unless @was_flagged

        redirect_back_or_to(dashboard_admin_path)
      end

      def report
        @check_in = CheckIn.find(params.expect(:id))
        authorize! :report, @check_in
        return redirect_back_or_to(dashboard_customer_path, alert: report_error_message) if report_error_message

        unless @check_in.report!(current_user)
          return redirect_back_or_to(dashboard_customer_path, alert: 'You have already reported this check-in.')
        end

        redirect_back_or_to(dashboard_customer_path, notice: 'Check-in reported.')
      end

      def clear_reports
        @check_in = CheckIn.find(params.expect(:id))
        authorize! :clear_reports, @check_in
        @check_in.update_column(:reports_count, 0) # rubocop:disable Rails/SkipsModelValidations

        redirect_back_or_to(dashboard_admin_path)
      end

      def create
        authorize! :create, CheckIn
        return render_no_charter_error if current_user.all_charters.none?

        @check_in = current_user.check_ins.new(check_in_params)

        ActiveRecord::Base.transaction do
          @check_in.save!
          attach_goals
        end

        render json: success_response, status: :created
      rescue ActiveRecord::RecordInvalid
        render json: error_response, status: :unprocessable_content
      end

      private

      def fetch_check_ins(offset)
        current_user.visible_check_ins
                    .visible_in_feed
                    .order(created_at: :desc)
                    .offset(offset)
                    .limit(20)
                    .includes(:goals, media_attachment: :blob)
      end

      def fetch_check_ins_total
        current_user.visible_check_ins.visible_in_feed.count
      end

      def toggle_flagged_status
        @was_flagged = @check_in.flagged_for_deletion
        updates = { flagged_for_deletion: !@was_flagged }
        updates[:updated_at] = Time.current unless @was_flagged
        @check_in.update_columns(updates) # rubocop:disable Rails/SkipsModelValidations
      end

      def enqueue_deletion_workflow
        CheckInMailer.deletion_notice(@check_in).deliver_later unless Rails.env.development?
        PurgeFlaggedCheckInsJob.set(wait: PurgeFlaggedCheckInsJob::GRACE_PERIOD)
                               .perform_later(@check_in.id)
      end

      def render_no_charter_error
        render json: {
          success: false,
          errors: ['You need to create a charter with goals before you can check in.']
        }, status: :unprocessable_content
      end

      def attach_goals
        return if goal_ids.empty?

        accessible = accessible_goals.where(id: goal_ids)
        @check_in.goals = accessible

        complete_ids = (complete_goal_ids & accessible.pluck(:id).map(&:to_s))
        accessible.where(id: complete_ids).find_each { |g| g.update!(status: true) } if complete_ids.any?
      end

      def accessible_goals
        charter_ids = current_user.all_charters.pluck(:id)
        return Goal.none if charter_ids.empty?

        Goal.where(owner_type: 'Charter', owner_id: charter_ids, status: false)
      end

      def goal_ids
        Array(params.dig(:check_in, :goal_ids)).compact_blank
      end

      def complete_goal_ids
        Array(params.dig(:check_in, :complete_goal_ids)).compact_blank
      end

      def check_in_params
        permitted = params.expect(check_in: [:check_in_type, :title, :caption, :media, { goal_ids: [],
                                                                                         complete_goal_ids: [] }])
        permitted.except(:goal_ids, :complete_goal_ids)
      end

      def success_response
        { success: true, message: 'Check-in submitted successfully!', check_in: check_in_json(@check_in) }
      end

      def error_response
        errors = @check_in&.errors&.full_messages
        { success: false, errors: errors.presence || ['Check-in could not be saved.'] }
      end

      def check_in_json(check_in)
        {
          id: check_in.id,
          check_in_type: check_in.check_in_type,
          title: check_in.title,
          caption: check_in.caption,
          created_at: check_in.created_at.strftime('%B %d, %Y at %I:%M %p'),
          media_url: check_in.media.attached? ? url_for(check_in.media) : nil,
          goals: check_in.goals.map { |g| { id: g.id, title: g.title } }
        }
      end

      def report_error_message
        return 'You cannot report your own check-in.' if @check_in.user == current_user

        nil
      end
    end
    # rubocop:enable Metrics/ClassLength
  end
end
