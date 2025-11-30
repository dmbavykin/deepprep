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
      safe_thread { score_answer },
      safe_thread { build_question }
    ]
    threads.each(&:join)
  end

  private

  attr_reader :interview, :question, :practice_session, :answer

  def safe_thread(&block)
    Thread.new do
      ActiveRecord::Base.connection_pool.with_connection { block.call }
    end
  end

  def score_answer
    ScoreAnswer.new(interview, practice_session, question, answer).call
  end

  def build_question
    return if practice_session.questions_limit_reached?

    BuildQuestion.new(interview, practice_session).call
  end
end
