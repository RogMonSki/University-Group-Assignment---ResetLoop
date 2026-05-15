# frozen_string_literal: true

# Serves tutorial steps from config/tutorial.yml and tracks user completion.
class TutorialsController < ApplicationController
  before_action :authenticate_user!

  def steps
    tutorial = YAML.safe_load_file(Rails.root.join('config/tutorial.yml'))
    render json: tutorial['steps']
  end

  def complete
    current_user.mark_tutorial_completed!
    head :ok
  end
end
