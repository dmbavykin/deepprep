class ScoreAnswer
  def initialize(interview, practice_session, question, answer)
    @interview = interview
    @question = question
    @practice_session = practice_session
    @answer = answer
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
    complete_practice_session if practice_session.questions_limit_reached?
  end

  private

  attr_reader :interview, :question, :practice_session, :answer

  def complete_practice_session
    practice_session.update!(score: calculate_average_score, state: :completed)
    # PracticeSessionMailer.report_email(practice_session.interview.user, practice_session).deliver_later
  end

  def calculate_average_score
    practice_session.interview_questions.joins(:question_answer).average("question_answers.score").to_i
  end
end
