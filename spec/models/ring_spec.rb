require "rails_helper"

RSpec.describe Ring do
  describe "#link" do
    it "adds a new redirection while preserving the ring" do
      new_redirection = build(:redirection)
      gabe = create(:redirection, slug: "gabe")
      edward = create(:redirection, slug: "edward")

      ring = Ring.new(new_redirection)
      ring.link

      expect(gabe.reload.next).to eq new_redirection
      expect(new_redirection.next).to eq edward
      expect(edward.reload.next).to eq gabe
      expect(Redirection.where(id: Ring::FAKE_ID)).to be_empty
    end

    it "handles moving from 0 to 1 redirection" do
      url = generate(:url)
      new_redirection = Redirection.new(slug: "foo", url: url, original_url: url)

      ring = Ring.new(new_redirection)
      ring.link

      new_redirection.reload
      expect(new_redirection.next).to eq new_redirection
      expect(new_redirection.previous).to eq new_redirection
      expect(Redirection.where(id: Ring::FAKE_ID)).to be_empty
    end

    it "handles moving from 1 to 2 redirections" do
      redirection = create(:redirection)

      url = generate(:url)
      new_redirection = Redirection.new(slug: "foo", url: url, original_url: url)
      ring = Ring.new(new_redirection)
      ring.link

      new_redirection.reload
      redirection.reload
      expect(new_redirection.next).to eq redirection
      expect(redirection.next).to eq new_redirection
      expect(Redirection.where(id: Ring::FAKE_ID)).to be_empty
    end
  end
end
