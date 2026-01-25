class FeedbackMailer < ApplicationMailer
  def outreach_email(user)
    @user = user
    @support_url = support_url(
      utm_source: "email",
      utm_medium: "feedback_outreach",
      "support_request[email]": user.email
    )
    mail(to: @user.email, subject: "Quick question about DeepPrep?")
  end
end
