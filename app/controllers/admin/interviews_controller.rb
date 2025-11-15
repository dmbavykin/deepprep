module Admin
  class InterviewsController < BaseController
    before_action :set_user, only: %i[show]

    def show
      @interview = @user.interviews.find(params[:id])
    end

    private

    def set_user
      @user = User.find(params[:user_id])
    end
  end
end
