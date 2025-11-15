class ScoreAnswer
  def initialize(interview_id, question_id)
    @interview = Interview.find(interview_id)
    @question = InterviewQuestion.find(question_id)
    @practice_session = question.practice_session
    @answer = @question.question_answer
  end

  def call
    return unless question.answered?

    practice_session.in_progress! if practice_session.ready?
    question.scoring!
    raw_data = Openai::ScoreAnswer.call(interview, practice_session, question)
    answer.score = raw_data[:score]
    answer.feedback = raw_data[:feedback]
    answer.save
    question.scored!
    practice_session.completed! unless practice_session.interview_questions.where.not(state: :scored).exists?
  end

  private

  attr_reader :interview, :question, :practice_session, :answer
end
