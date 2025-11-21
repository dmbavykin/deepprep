class PracticeSessionsController < ApplicationController
  before_action :authenticate_user!

  def create
    interview = current_user.interviews.find(params[:interview_id])
    practice_session = interview.practice_sessions.build
    authorize practice_session

    if practice_session.save
      BuildQuestions.new(practice_session.interview_id, practice_session.id, warm_up: true).call
      BuildQuestionsJob.perform_async(practice_session.interview_id, practice_session.id)
      redirect_to interview_path(interview), notice: t("practice_sessions.create_notice")
    else
      redirect_to interview_path(interview), alert: "Something went wrong"
    end
  end

  def show
    @interview = current_user.interviews.find(params[:interview_id])
    @practice_session = @interview.practice_sessions.includes(interview_questions: :question_answer).find(params[:id])
  end

  def destroy
    interview = current_user.interviews.find(params[:interview_id])
    practice_session = interview.practice_sessions.find(params[:id])

    if practice_session.destroy
      redirect_to interview_path(interview), success: "Practice session has been deleted"
    else
      redirect_to interview_path(interview), alert: "Can not delete it"
    end
  end
end
