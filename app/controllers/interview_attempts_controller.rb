class InterviewAttemptsController < ApplicationController
  before_action :authenticate_user!

  def create
    interview = current_user.interviews.find(params[:interview_id])
    interview_attempt = interview.interview_attempts.build

    if interview_attempt.save
      redirect_to interview_path(interview)
    else
      redirect_to interview_path(interview), alert: 'Something went wrong'
    end
  end

  def show
    @interview = current_user.interviews.find(params[:interview_id])
    @attempt = @interview.interview_attempts.includes(:interview_questions).find(params[:id])
  end
end
