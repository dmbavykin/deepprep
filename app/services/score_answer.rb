class ScoreAnswer
  def initialize(interview_id, question_id)
    @interview = Interview.find(interview_id)
    @question = InterviewQuestion.find(question_id)
    @practice_session = question.practice_session
    @answer = @question.question_answer
  end

  def call
    return unless question.answered?

    question.scoring!
    raw_data = Openai::ScoreAnswer.new(interview, practice_session, question).call
    answer.score = raw_data[:score]
    answer.feedback = raw_data[:feedback]
    answer.save
    question.scored!
  end

  private

  attr_reader :interview, :question, :practice_session, :answer
end
