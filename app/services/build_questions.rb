class BuildQuestions
  def initialize(interview_id, practice_session_id)
    @interview = Interview.find(interview_id)
    @practice_session = interview.practice_sessions.find(practice_session_id)
  end

  def call
    return if !practice_session.pending? || practice_session.interview_questions.exists?

    raw_data = Openai::BuildQuestions.call(interview, practice_session)
    # result = InterviewQuestion.insert_all(raw_data) # Needs adjustment to push all needed attributes
    # InterviewQuestion.transaction do # Causing a problem with sharing Primary Key
    #
    # end
    raw_data.each do |question|
      practice_session.interview_questions.create(question)
    end
    practice_session.ready!
  end

  private

  attr_reader :interview, :practice_session
end
