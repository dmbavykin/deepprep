class InterviewQuestionsController < ApplicationController
  before_action :authenticate_user!

  def show
    @interview = current_user.interviews.find(params[:interview_id])
    @practice_session = @interview.practice_sessions.find(params[:practice_session_id])
    @question = @practice_session.interview_questions.find(params[:id])
    @answer = QuestionAnswer.find_or_initialize_by(interview_question_id: @question.id)
  end

  def next
    @interview = current_user.interviews.find(params[:interview_id])
    @practice_session = @interview.practice_sessions.find(params[:practice_session_id])
    @question = @practice_session.interview_questions.pending.first

    if @question
      redirect_to interview_practice_session_question_path(@interview, @practice_session, @question),
                  success: 'Here is your next question'
    else
      redirect_to interview_practice_session_path(@interview, @practice_session),
                  notice: "You have answered all the questions"
    end
  end
end
