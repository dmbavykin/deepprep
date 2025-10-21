class BuildQuestionsJob < ApplicationJob
  queue_as :critical

  def perform(interview_id, practice_sessions_id)
    BuildQuestions.new(interview_id, practice_sessions_id).call
  end
end
