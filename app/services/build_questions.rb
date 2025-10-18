class BuildQuestions
  def initialize(interview, practice_session_id)
    @interview = interview
    @practice_session = interview.practice_sessions.find(practice_session_id)
  end

  def call
    return if practice_session.interview_questions.exists?

    raw_data = Openai::BuildQuestions.new(interview, practice_session).call
    # result = InterviewQuestion.insert_all(raw_data)
    InterviewQuestion.transaction do
      raw_data.each do |question|
        practice_session.interview_questions.create(question)
      end
    end
    practice_session.ready!
  end

  private

  attr_reader :interview, :practice_session
end
