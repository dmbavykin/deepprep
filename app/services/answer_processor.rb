class AnswerProcessor
  def initialize(interview, practice_session, question, answer)
    @interview = interview
    @question = question
    @practice_session = practice_session
    @answer = answer
  end

  def call
    question.answered!
    threads = [
      Thread.new { score_answer },
      Thread.new { build_question }
    ]
    threads.each(&:join)
  end

  private

  attr_reader :interview, :question, :practice_session, :answer

  def score_answer
    ScoreAnswer.new(interview, practice_session, question, answer).call
  end

  def build_question
    return if practice_session.questions_limit_reached?

    BuildQuestion.new(interview, practice_session).call
  end
end
