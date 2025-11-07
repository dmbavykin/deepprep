module Admin
  class DashboardController < BaseController
    def index
      @users_count = User.count
      @subscriptions_count = Subscription.count
      @interviews_count = Interview.count
      @new_users_today_count = User.where("created_at > ?", Time.now.beginning_of_day).count
    end
  end
end
