class QuestionAnswersController < ApplicationController
  before_action :authenticate_user!

  def index
    @interview = current_user.interviews.find(params[:interview_id])
    @practice_session = @interview.practice_sessions.includes(:interview_questions).find(params[:practice_session_id])
    @question = @practice_session.interview_questions.pending.order("RANDOM()").first
  end

  def create
    # interview = current_user.interviews.find(params[:interview_id])
    # practice_session = interview.practice_sessions.build
    #
    # if practice_session.save
    #   BuildQuestionsJob.perform_async(practice_session.interview_id, practice_session.id)
    #   redirect_to interview_path(interview)
    # else
    #   redirect_to interview_path(interview), alert: 'Something went wrong'
    # end
  end
end
