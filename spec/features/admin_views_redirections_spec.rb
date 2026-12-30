require "rails_helper"

RSpec.describe "Admin views redirections" do
  it "cannot get in if they do not know the username or password" do
    redirection = create(:redirection)
    admin_login(admin_wrong_username, admin_wrong_password)
    visit admin_root_path

    expect(page).not_to have_text(redirection.slug)
    expect(page).to have_text("Access denied")
  end

  it "sees list of redirections" do
    admin_login
    visit admin_root_path

    Redirection.all.each do |redirection|
      expect(page).to have_text(redirection.slug)
      expect(page).to have_text(redirection.url)
      expect(page).to have_text(redirection.original_url)
    end
  end

  it "sorts them by name or last seen" do
    created_first_seen_a_long_time_ago = create(:redirection, last_seen_at: 1.year.ago)
    created_second_seen_recently = create(:redirection, last_seen_at: 1.month.ago)
    created_second_seen_recently.update!(next: created_first_seen_a_long_time_ago)
    created_first_seen_a_long_time_ago.update!(next: created_second_seen_recently)

    admin_login
    visit admin_root_path

    find(".redirection", text: created_first_seen_a_long_time_ago.slug)
    # default order is next_id in descending order.
    # Since there are only two redirections, the next_id of the later-created one will be equal to
    # the ID of the earlier-created one, which is lower.
    expect(redirection_node(created_first_seen_a_long_time_ago)).to appear_before(redirection_node(created_second_seen_recently))

    visit "/created_second_seen_recently/next"
    visit admin_root_path
    click_on("Most recently seen")

    expect(redirection_node(created_second_seen_recently)).to appear_before(redirection_node(created_first_seen_a_long_time_ago))

    click_on("Least recently seen")

    expect(redirection_node(created_first_seen_a_long_time_ago)).to appear_before(redirection_node(created_second_seen_recently))
  end

  def redirection_node(redirection)
    find(".redirection", text: redirection.slug)
  end
end
