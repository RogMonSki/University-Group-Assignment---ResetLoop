# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Error pages' do
  it 'renders 404 page for nonexistent routes', :error_page do
    get '/nonexistent_route_that_does_not_exist'
    expect(response).to have_http_status(:not_found)
  end
end
