Rails.application.routes.draw do
  root "audits#index"
  get "/login", to: "sessions#new"
  post "/login", to: "sessions#create"
  delete "/logout", to: "sessions#destroy"
  resources :users, only: [:index, :new, :create]
  resources :checklists do
    resources :checklist_items, only: [:create, :destroy]
  end
  resources :audits do
    member do
      patch :reschedule
      patch :submit_review
      get :report
      post :ai_summary
    end
    resources :responses, only: [:create, :update]
    resources :findings, only: [:create, :update] do
      member do
        patch :resolve
        patch :verify
        post :ai_suggest
      end
    end
  end
end
