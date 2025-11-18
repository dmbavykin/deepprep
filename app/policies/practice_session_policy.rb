class PracticeSessionPolicy < ApplicationPolicy
  def create?
    user.interviews.joins(:practice_sessions).count < 1 || user.subscriptions.where("current_period_end > NOW()").exists?
  end

  class Scope < ApplicationPolicy::Scope
  end
end
