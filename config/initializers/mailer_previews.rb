# frozen_string_literal: true

# Add spec/mailers/previews to the ActionMailer preview search path.
# This allows mailer previews to live alongside RSpec specs instead of
# the default test/ directory (which this project does not use).
path = Rails.root.join('spec/mailers/previews')
ActionMailer::Base.preview_paths << path unless ActionMailer::Base.preview_paths.include?(path)
