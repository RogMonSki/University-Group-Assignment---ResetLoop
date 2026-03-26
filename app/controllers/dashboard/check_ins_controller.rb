# frozen_string_literal: true

module Dashboard
  # Handles creation and admin management of user check-ins (video, text, photo, voice).
  class CheckInsController < ApplicationController
    before_action :authenticate_user!

    def flag
      @check_in = CheckIn.find(params[:id])
      authorize! :flag, CheckIn
      @check_in.update!(flagged_for_deletion: !@check_in.flagged_for_deletion)
      redirect_back_or_to(dashboard_admin_path)
    end

    def create
      authorize! :create, CheckIn
      @check_in = current_user.check_ins.new(check_in_params)

      if @check_in.save
        render json: success_response, status: :created
      else
        render json: error_response, status: :unprocessable_content
      end
    end

    private

    def check_in_params
      params.expect(check_in: %i[check_in_type title caption media])
    end

    def success_response
      { success: true, message: 'Check-in submitted successfully!', check_in: check_in_json(@check_in) }
    end

    def error_response
      { success: false, errors: @check_in.errors.full_messages }
    end

    def check_in_json(check_in)
      {
        id: check_in.id,
        check_in_type: check_in.check_in_type,
        title: check_in.title,
        caption: check_in.caption,
        created_at: check_in.created_at.strftime('%B %d, %Y at %I:%M %p'),
        media_url: check_in.media.attached? ? url_for(check_in.media) : nil
      }
    end
  end
end
