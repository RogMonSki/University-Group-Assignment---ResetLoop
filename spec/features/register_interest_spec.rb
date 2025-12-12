RSpec.describe "Register Interest", type: :feature do
  it "creates an interest" do
    visit register_interest_path

    fill_in "Username", with: "Test"
    fill_in "Email", with: "test@mail.com"
    fill_in "Phone", with: "123"
    fill_in "Details", with: "Something"
    click_button "Submit"

    expect(page).to have_content("Thank you for registering")
  end
end
