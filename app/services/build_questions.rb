class BuildQuestions
  def initialize(interview_id, practice_session_id, warm_up: false)
    @interview = Interview.find(interview_id)
    @practice_session = interview.practice_sessions.find(practice_session_id)
    @warm_up = warm_up
  end

  def call
    warm_up ? create_warm_up_questions : create_rest_questions
  end

  private

  def create_rest_questions
    return unless practice_session.pending?

    store_questions(generate_questions_data)
    practice_session.ready!
  end

  def create_warm_up_questions
    store_questions(generate_questions_data)
  end

  def store_questions(questions_data)
    questions_data.each do |question|
      practice_session.interview_questions.create(question)
    end
  end

  def generate_questions_data
    Openai::BuildQuestions.call(interview, practice_session, warm_up:)
  end





  attr_reader :interview, :practice_session, :warm_up
end
