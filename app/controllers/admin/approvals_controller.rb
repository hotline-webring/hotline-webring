class Admin::ApprovalsController < AdminController
  def create
    redirection = Redirection.find(params[:redirection_id])
    if redirection.update(approved_at: Time.current)
      flash[:success] = "Approved #{redirection.slug}"
    else
      flash[:error] = "Something went wrong"
    end
    redirect_to admin_redirections_path
  end
end
