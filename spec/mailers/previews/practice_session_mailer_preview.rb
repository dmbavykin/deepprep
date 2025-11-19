class PracticeSessionMailerPreview < ActionMailer::Preview
  def reminder_email
    user = User.first || User.new(email: "test@example.com")
    ps = PracticeSession.first || PracticeSession.new(id: 1, interview_id: 1)
    PracticeSessionMailer.reminder_email(user, ps)
  end

  def report_email
    user = User.first || User.new(email: "demo@example.com", name: "Demo User")
    practice_session = PracticeSession.includes(:interview, :interview_questions).first || build_fake_session

    PracticeSessionMailer.report_email(user, practice_session)
  end

  private

  def build_fake_session
    interview = Interview.new(id: 123, role: "Backend Engineer", company_url: "https://example.com")

    practice_session = PracticeSession.new(id: 456, interview: interview, state: :completed)

    practice_session.define_singleton_method(:interview_questions) do
      Array.new(10) do |i|
        InterviewQuestion.new(id: i + 1, question: "Example question #{i + 1}")
      end
    end

    practice_session
  end
end
