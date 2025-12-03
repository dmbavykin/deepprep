Rails.application.routes.draw do
  mount Sidekiq::Web => "/sidekiq"

  devise_for :users, controllers: {
    omniauth_callbacks: "users/omniauth_callbacks"
  }

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "pages#home"

  get :pricing, to: "pages#pricing", as: :pricing
  get :privacy_policy, to: "pages#privacy_policy", as: :privacy_policy
  get :support, to: "pages#support", as: :support

  resources :interviews, except: %i[edit update] do
    resources :practice_sessions, only: %i[create show destroy] do
      resources :questions, controller: :interview_questions, only: %i[show] do
        post :next, on: :collection
      end
      resources :answers, controller: :question_answers, only: %i[index create]
    end
  end

  resources :subscriptions, only: %i[create] do
    get :success, on: :collection
    get :cancel, on: :collection
    post :portal, on: :collection
  end

  resources :stripe_webhooks, only: :create
  resources :support_requests, only: :create

  namespace :admin do
    root to: "dashboard#index"
    resources :support_requests, only: %i[index show destroy]

    resources :users do
      resources :interviews, only: :show do
        resources :practice_sessions, only: :show do
          post :remind, on: :member

          resources :answers, controller: :question_answers, only: %i[show] do
            post :score, on: :member
          end
        end
      end
    end
  end
end
