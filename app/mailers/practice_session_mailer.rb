class PracticeSessionMailer < ApplicationMailer
  def reminder_email(user, practice_session)
    @user = user
    utm_params = { utm_source: "email", utm_medium: "reminder" }
    @resume_url = interview_practice_session_url(practice_session.interview_id, practice_session.id, utm_params)

    mail(
      to: @user.email,
      subject: "You left a practice session unfinished - ready to continue?"
    )
  end

  def report_email(user, practice_session)
    @user = user
    @practice_session = practice_session
    @interview = practice_session.interview
    @total_questions = practice_session.interview_questions.size

    utm_params = { utm_source: "email", utm_medium: "report" }

    @report_url = interview_practice_session_url(@practice_session.interview_id, @practice_session.id, utm_params)

    mail(to: @user.email, subject: "Your practice session report is ready")
  end
end
