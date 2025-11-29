class QuestionAnswersController < ApplicationController
  before_action :authenticate_user!

  def index
    @interview = current_user.interviews.find(params[:interview_id])
    @practice_session = @interview.practice_sessions.find(params[:practice_session_id])
    @question = @practice_session.interview_questions.pending.order("RANDOM()").first
    unless @question
      all_questions_answered_redirect and return
    end
    @answer = @question.build_question_answer
  end

  def create
    @interview = current_user.interviews.find(params[:interview_id])
    @practice_session = @interview.practice_sessions.find(params[:practice_session_id])
    @question = @practice_session.interview_questions.find(answer_params[:interview_question_id])
    @answer = @question.build_question_answer(answer_params)

    if @answer.save
      AnswerProcessor.new(@interview, @practice_session, @question, @answer).call
      if @practice_session.interview_questions.pending.exists?
        redirect_to interview_practice_session_question_path(@interview, @practice_session, @question),
                    success: "Your answer has been scored. Please check the feedback."
      else
        all_questions_answered_redirect
      end
    else
      render "interview_questions/show", status: :unprocessable_entity
    end
  end

  private

  def all_questions_answered_redirect
    redirect_to(
      interview_practice_session_path(@interview, @practice_session),
      success: "You answered all the questions! Here is the full report"
    )
  end

  def answer_params
    params.require(:question_answer).permit(:content, :interview_question_id)
  end
end
