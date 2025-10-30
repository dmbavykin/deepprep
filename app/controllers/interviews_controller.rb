class InterviewsController < ApplicationController
  before_action :authenticate_user!

  def index
    @interviews = current_user.interviews
  end

  def new
    @interview = Interview.new
    authorize @interview
  end

  def create
    @interview = current_user.interviews.new(interview_params)
    if @interview.save
      redirect_to interview_path(@interview)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @interview = current_user.interviews.includes(:practice_sessions).find(params[:id])
  end

  def destroy
    interview = current_user.interviews.find(params[:id])
    if interview.destroy
      redirect_to interviews_path, success: "Interview has been deleted"
    else
      redirect_to interviews_path, alert: "Can not delete it"
    end
  end

  private

  def interview_params
    params.require(:interview).permit(:company_url, :role, :job_description)
  end
end
