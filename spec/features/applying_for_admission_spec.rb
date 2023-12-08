require "rails_helper"

RSpec.feature "User applies to be part of the webring" do
  scenario "and sees a message" do
    new_url = "https://example.com/foo"
    new_slug = "cool-new-slug"

    page.driver.header("Referer", new_url)
    visit next_path(slug: new_slug)

    expect(Redirection.where(slug: new_slug)).to be_empty
    expect(page).to have_text("We've received your application")
  end

  scenario "and the admin approves" do
    # TODO
  end
end
