class UsersEligibleForFeedbackOutreach
  def self.call(limit: 500)
    User
      .joins(interviews: { practice_sessions: { interview_questions: :question_answer } })
      .where.not(question_answers: { score: nil })
      .distinct
      .order("users.created_at DESC")
      .limit(limit)
  end
end
