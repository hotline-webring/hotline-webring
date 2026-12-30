require "rails_helper"

RSpec.describe FilterHelper do
  include ActionView::Helpers

  it "merges in existing URL parameters" do
    # Add some params
    allow(request).to receive(:query_parameters).and_return(
      {"a" => "b", "c" => "d", "1" => "2"}
    )

    result = helper.merge_params({:a => "3", "1" => "zee"})
    query = Rack::Utils.parse_nested_query(URI.parse(result).query)
    expect(query).to eq({"a" => "3", "c" => "d", "1" => "zee"})
  end
end
