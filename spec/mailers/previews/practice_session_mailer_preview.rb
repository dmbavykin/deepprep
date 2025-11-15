class PracticeSessionMailerPreview < ActionMailer::Preview
  def reminder_email
    user = User.first || User.new(email: "test@example.com")
    ps = PracticeSession.first || PracticeSession.new(id: 1, interview_id: 1)

    PracticeSessionMailer.reminder_email(user, ps)
  end
end
