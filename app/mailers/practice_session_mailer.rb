class PracticeSessionMailer < ApplicationMailer
  def reminder_email(user, practice_session)
    @user = user
    @resume_url = interview_practice_session_url(practice_session.interview_id, practice_session.id)

    mail(
      to: @user.email,
      subject: "You left a practice session unfinished - ready to continue?"
    )
  end
end
