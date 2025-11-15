class InterviewPolicy < ApplicationPolicy
  def new?
    user.interviews.count < 1 || user.subscriptions.where("current_period_end > NOW()").exists?
  end

  class Scope < ApplicationPolicy::Scope
  end
end
