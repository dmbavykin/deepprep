class PracticeSessionsController < ApplicationController
  before_action :authenticate_user!

  def create
    interview = current_user.interviews.find(params[:interview_id])
    practice_session = interview.practice_sessions.build
    authorize practice_session

    if practice_session.save
      question = BuildQuestion.new(interview, practice_session).call
      redirect_to interview_practice_session_question_path(interview, practice_session, question),
                  notice: t("practice_sessions.create_notice")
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
    authorize practice_session

    if practice_session.destroy
      redirect_to interview_path(interview), success: "Practice session has been deleted"
    else
      redirect_to interview_path(interview), alert: "Can not delete it"
    end
  end
end
