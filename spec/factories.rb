FactoryBot.define do
  factory :blocked_referrer do
    sequence(:uri_pattern) { |n| "evil#{n}.com/*" }
  end

  sequence(:url) { |n| "http://example#{n}.com" }

  factory :redirection do
    sequence(:slug) { |n| "slug#{n}" }
    url
    next_id { Ring::FAKE_ID }
    original_url { "#{url}?original" }

    trait :approved do
      approved_at { Time.current }
    end

    trait :unapproved do
      approved_at { nil }
    end

    after(:create) do |redirection|
      if redirection.next_id == Ring::FAKE_ID
        Ring.new(redirection).link
      end
    end
  end
end
