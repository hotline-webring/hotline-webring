require "rails_helper"

RSpec.describe Redirection do
  describe "associations" do
    it {
      should belong_to(:next)
        .class_name("Redirection")
        .optional(true)
    }
    it {
      should have_one(:previous)
        .class_name("Redirection")
        .with_foreign_key("next_id")
    }
  end

  describe "validations" do
    it { should validate_presence_of :slug }
    it { should validate_presence_of :url }

    context "uniqueness" do
      before { create(:redirection) }

      it { should validate_uniqueness_of :next_id }
      it { should validate_uniqueness_of :slug }
    end

    it "ignores `www` subdomain when comparing URLs for uniqueness" do
      old_slug = "old"
      old_url = "http://foo.com"
      new_url = "https://www.foo.com"
      RedirectionCreation.perform(old_url, old_slug, open: true)

      redirection = Redirection.new(url: new_url)
      redirection.validate

      expect(redirection.errors[:url]).to include(
        "is already taken by #{old_slug}"
      )
    end

    it "ignores protocol when comparing URLs for uniqueness" do
      old_slug = "old"
      old_url = "http://www.foo.com"
      new_url = "https://www.foo.com"
      RedirectionCreation.perform(old_url, old_slug, open: true)

      redirection = Redirection.new(url: new_url)
      redirection.validate

      expect(redirection.errors[:url]).to include(
        "is already taken by #{old_slug}"
      )
    end

    it "ignores trailing slash when comparing URLs for uniqueness" do
      old_slug = "old"
      old_url = "http://www.foo.com"
      new_url = "https://www.foo.com/"
      RedirectionCreation.perform(old_url, old_slug, open: true)

      redirection = Redirection.new(url: new_url)
      redirection.validate

      expect(redirection.errors[:url]).to include(
        "is already taken by #{old_slug}"
      )
    end

    it "ignores self when validating slug uniqueness" do
      redirection = create(:redirection, slug: "funky")
      redirection.update(slug: "monkey")

      expect(redirection.errors).to be_empty
    end
  end

  describe ".in_ring_order" do
    it "returns redirections in the order they appear next in the ring" do
      create_list(:redirection, 3)
      first = Redirection.order(id: :asc).first
      next_one = first.next
      final = next_one.next

      expect(Redirection.in_ring_order).to match_array([first, next_one, final])
    end
  end

  describe ".latest_first" do
    it "returns the redirections with the most recently created first" do
      redirection = create(:redirection)
      edward = create(:redirection, slug: "edward")
      gabe = create(:redirection, slug: "gabe")

      expect(Redirection.latest_first).to eq([gabe, edward, redirection])
    end
  end

  describe ".most_recent" do
    it "returns the one, most recently created redirection" do
      redirection = create(:redirection)

      expect(Redirection.most_recent).to eq(redirection)
    end
  end

  describe ".order_nulls_last" do
    it "ensures null columns are always last" do
      recently = create(:redirection, last_seen_at: 1.day.ago)
      a_while_ago = create(:redirection, last_seen_at: 10.days.ago)
      never = create(:redirection, last_seen_at: nil)
      set = Redirection.where(id: [recently, a_while_ago, never])

      last_seen_desc = set.order_nulls_last(
        {"sort_key" => "last_seen_at", "sort_dir" => "desc"}
      )
      last_seen_asc = set.order_nulls_last(
        {"sort_key" => "last_seen_at", "sort_dir" => "asc"}
      )

      expect(last_seen_desc).to eq([recently, a_while_ago, never])
      expect(last_seen_asc).to eq([a_while_ago, recently, never])
    end
  end

  describe ".approved" do
    it "returns only explicitly approved redirections" do
      Redirection.destroy_all
      approved = create(:redirection, approved_at: Time.current)
      _unapproved = create(:redirection, approved_at: nil)
      expect(Redirection.approved).to eq [approved]
    end
  end

  describe ".not_yet_approved" do
    it "returns only unapproved redirections" do
      Redirection.destroy_all
      _approved = create(:redirection, approved_at: Time.current)
      unapproved = create(:redirection, approved_at: nil)
      expect(Redirection.count).to eq 2
      expect(Redirection.not_yet_approved.length).to eq 1
      expect(Redirection.not_yet_approved).to eq [unapproved]
    end
  end

  describe "#next_url" do
    it "returns the url of the next referenced redirection" do
      first = create(:redirection)
      redirection = build(:redirection)
      Ring.new(redirection).link

      first.reload
      expect(first.next_url).to eq(redirection.url)
    end
  end

  describe "#previous_url" do
    it "returns the url of the previous referenced redirection" do
      first = create(:redirection, url: "http://edwardloveall.com", slug: "edward")
      redirection = build(:redirection)
      Ring.new(redirection).link

      expect(first.previous_url).to eq(redirection.url)
      expect(redirection.previous_url).to eq(first.url)
    end
  end

  describe "#tag_uri" do
    it "returns a properly formatted id string" do
      redirection = create(
        :redirection,
        created_at: DateTime.new(1999, 2),
        url: "http://example.com"
      )
      id = "tag:hotlinewebring.club,1999-02-01T00:00:00Z:http://example.com"

      expect(redirection.tag_uri).to eq(id)
    end
  end

  describe "#unlink" do
    it "destroys the redirection" do
      redirection = create(:redirection)

      redirection.unlink

      expect(Redirection.exists?(id: redirection.id)).to be_falsey
    end

    it "links the redirection's previous to its next" do
      gabe = create(:redirection, slug: "gabe")
      edward = create(:redirection, slug: "edward")
      redirection = create(:redirection)

      redirection.unlink

      edward.reload
      gabe.reload
      expect(edward.next).to eq gabe
      expect(gabe.next).to eq edward
    end
  end

  describe "#approve" do
    it "changes an unapproved redirection to approved" do
      redirection = create(:redirection, :unapproved)
      redirection.approve

      expect(redirection.reload).to be_approved
    end

    it "does nothing when the redirection is already approved" do
      approved_at = 1.year.ago
      redirection = create(:redirection, approved_at:)

      redirection.approve

      redirection.reload
      expect(redirection).to be_approved
      expect(redirection.approved_at).to eq approved_at
    end
  end

  describe "#approved?" do
    it "is true when the redirection has been explicitly approved" do
      redirection = Redirection.new(approved_at: Time.current)
      expect(redirection).to be_approved
    end
    it "is false when the redirection has not yet been approved" do
      redirection = Redirection.new(approved_at: nil)
      expect(redirection).not_to be_approved
    end
  end
end
