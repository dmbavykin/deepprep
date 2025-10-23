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
      ScoreAnswerJob.perform_async(@interview.id, @question.id)
      @question.answered!
      if @practice_session.interview_questions.pending.exists?
        redirect_to interview_practice_session_answers_path(@interview, @practice_session),
                    success: "Submitted answer is being scored! Here is next question"
      else
        all_questions_answered_redirect
      end
    else
      render :index, status: :unprocessable_entity
    end
  end

  private

  def all_questions_answered_redirect
    redirect_to(
      interview_practice_session_path(@interview, @practice_session),
      success: "You answered all the questions! It may take a minute to give a score for all of them."
    )
  end

  def answer_params
    params.require(:question_answer).permit(:content, :interview_question_id)
  end
end
