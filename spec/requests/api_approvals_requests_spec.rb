require "rails_helper"

RSpec.describe "API approval requests" do
  describe "Creating" do
    context "if API token is incorrect" do
      it "returns a 401 status code" do
        redirection = create(:redirection, :unapproved)

        post api_redirection_approvals_path(redirection.slug)

        expect(response.status).to eq 401
        expect(redirection.reload.approved_at).to be_nil
      end
    end

    it "approves the redirection" do
      redirection = create(:redirection, :unapproved)

      post api_redirection_approvals_path(redirection.slug),
        headers: {
          Authorization: "Bearer #{ApiController::API_TOKEN}"
        }

      expect(response.status).to eq 201
      expect(JSON.parse(response.body)["success"]).to eq true
      expect(redirection.reload.approved_at).not_to be_nil
    end
  end
end
