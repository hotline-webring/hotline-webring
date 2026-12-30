class Api::ApprovalsController < ApiController
  def create
    redirection = Redirection.find_by!(slug: params[:redirection_slug])

    if redirection.approve
      render json: {success: true}, status: 201
    else
      render json: {success: false}, status: 500
    end
  end
end
