class ScoreAnswerJob < ApplicationJob
  queue_as :critical

  def perform(interview_id, question_id)
    ScoreAnswer.new(interview_id, question_id).call
  end
end
