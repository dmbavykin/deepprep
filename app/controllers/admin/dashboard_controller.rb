module Admin
  class DashboardController < BaseController
    def index
      @users_count = User.count
      @subscriptions_count = Subscription.count
      @interviews_count = Interview.count
    end
  end
end
