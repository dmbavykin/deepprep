module Admin
  class SupportRequestsController < BaseController
    before_action :set_user, only: %i[show destroy]

    def index
      @pagy, @support_requests = pagy(:offset, SupportRequest.includes(:user).order(created_at: :desc))
    end

    def show
    end

    def destroy
      if @support_request.destroy
        redirect_to admin_support_requests_path, notice: "User was successfully deleted."
      else
        redirect_to admin_support_requests_path, alert: "Someting went wrong."
      end
    end

    private

    def set_user
      @support_request = SupportRequest.find(params[:id])
    end
  end
end
