module Admin
  class QuestionAnswersController < BaseController
    before_action :set_answer, only: %i[show score]

    def show
      @user = User.find(params[:user_id])
      @interview = @user.interviews.find(params[:interview_id])
      @practice_session = @interview.practice_sessions.find(params[:practice_session_id])
    end

    def score
      ScoreAnswerJob.perform_async(params[:interview_id], @answer.interview_question_id)
    end

    private

    def set_answer
      @answer = QuestionAnswer.find(params[:id])
    end
  end
end
