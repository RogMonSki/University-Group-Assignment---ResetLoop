# frozen_string_literal: true

RSpec.shared_examples 'a mailer with default from address' do
  it "uses the application's default from address" do
    expect(mail.from).to eq(['no-reply@sheffield.ac.uk'])
  end
end
