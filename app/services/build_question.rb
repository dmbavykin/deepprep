class BuildQuestion
  def initialize(interview, practice_session)
    @interview = interview
    @practice_session = practice_session
  end

  def call
    question_data = Openai::BuildQuestion.call(interview, practice_session)
    question = practice_session.interview_questions.create(question_data)
    practice_session.ready! if practice_session.pending?
    question
  end

  private

  attr_reader :interview, :practice_session
end
