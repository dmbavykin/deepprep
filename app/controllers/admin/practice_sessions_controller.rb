module Admin
  class PracticeSessionsController < BaseController
    before_action :set_variables, only: %i[show remind]
    def show
    end

    def remind
      if PracticeSessionMailer.reminder_email(@user, @practise_session).deliver_later
        redirect_to admin_user_interview_practice_session_path(@user, @interview, @practise_session),
                    success: "Email has been sent"
      else
        redirect_to admin_user_interview_practice_session_path(@user, @interview, @practise_session),
                    alert: "Something went wrong"
      end
    end

    private

    def set_variables
      @user = User.find(params[:user_id])
      @interview = @user.interviews.find(params[:interview_id])
      @practice_session = @interview.practice_sessions.includes(interview_questions: :question_answer).find(params[:id])
    end
  end
end
