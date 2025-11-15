module Admin
  class PracticeSessionsController < BaseController
    def show
      @user = User.find(params[:user_id])
      @interview = @user.interviews.find(params[:interview_id])
      @practise_session = @interview.practice_sessions.includes(interview_questions: :question_answer).find(params[:id])
    end
  end
end
