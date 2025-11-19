class SupportRequestsController < ApplicationController
  def create
    @support_request = SupportRequest.new(support_request_params)
    @support_request.user = current_user if user_signed_in?
    @support_request.metadata = {
      user_agent: request.user_agent,
      ip: request.remote_ip,
      referrer: request.referrer,
      utm: extract_utm_params
    }.compact

    if @support_request.save
      redirect_to support_path, notice: "Your support request has been submitted successfully."
    else
      render "pages/support", status: :unprocessable_entity
    end
  end

  private

  def support_request_params
    params.require(:support_request).permit(:request_type, :email, :subject, :message)
  end

  def extract_utm_params
    utms = params.to_unsafe_h.select { |k, _| k.start_with?("utm_") }
    utms.presence
  end
end
