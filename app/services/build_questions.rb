class BuildQuestions
  def initialize(interview, attempt_id)
    @interview = interview
    @attempt = interview.interview_attempts.find(attempt_id)
  end

  def call
    return if attempt.interview_questions.exists?

    raw_data = Openai::BuildQuestions.new(interview, attempt).call
    # result = InterviewQuestion.insert_all(raw_data)
    InterviewQuestion.transaction do
      raw_data.each do |question|
        attempt.interview_questions.create(question)
      end
    end
    attempt.ready!
  end

  private

  attr_reader :interview, :attempt
end
