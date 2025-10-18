class BuildQuestionsJob
  include Sidekiq::Job

  def perform(interview_id, practice_sessions_id)
    interview = Interview.find(interview_id)
    BuildQuestions.new(interview, practice_sessions_id).call
  end
end
