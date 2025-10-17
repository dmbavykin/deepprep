class InterviewsController < ApplicationController
  before_action :authenticate_user!

  def index
    @interviews = current_user.interviews
  end

  def new
    @interview = Interview.new
  end

  def create
    @interview = current_user.interviews.new(interview_params)
    if @interview.save
      redirect_to interview_path(@interview)
    else
      render :new
    end
  end

  def show
    @interview = current_user.interviews.includes(:interview_attempts).find(params[:id])
  end

  private

  def interview_params
    params.require(:interview).permit(:company_url, :role, :job_description)
  end
end
