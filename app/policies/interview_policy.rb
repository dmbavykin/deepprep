class InterviewPolicy < ApplicationPolicy
  def new?
    user.interviews.count < 1 || user.subscriptions.active.exists?
  end

  class Scope < ApplicationPolicy::Scope
  end
end
