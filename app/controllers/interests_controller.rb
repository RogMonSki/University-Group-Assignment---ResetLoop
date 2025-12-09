class InterestsController < ApplicationController
  before_action :authenticate_user!
  def new
    @interest = Interest.new
  end
  def create
    @interest = Interest.new(interest_params)
    
    if @interest.save
      # Success -> to dashboard
      redirect_to dashboard_path, notice: 'Successfully registered interest. Thank you!'
    else
      # Failed
      redirect_to register_interest_path, alert: 'Failed to register interest.'
    end
  end

  private

  def interest_params
    # using user_id, contact_preference, notes from the view file.
    params.require(:interest).permit(:contact_preference, :notes, :user_id)
  end

  def index
    @monthly_interests = Interest.group_by_month(:created_at, format: "%Y-%m").count

    @labels = @monthly_interests.keys
    @data = @monthly_interests.values
  end
end
