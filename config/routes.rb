Rails.application.routes.draw do
  # Renderのヘルスチェック用。ApplicationControllerを経由しないため認証不要かつ軽量。
  get "up" => "rails/health#show", as: :rails_health_check
  # 停止防止。DBの予約(keep_alive:schedule)から10分ごとに呼ばれる。認証不要。
  get "ping" => "ping#show"

  root "programs#index"
  get "/settings", to: "settings#index", as: :settings

  get 'login', to: 'sessions#new'
  post 'login', to: 'sessions#create'
  delete 'logout', to: 'sessions#destroy'

  resources :programs, except: [:new, :show] do
    collection do
      get :list
    end

    member do
      patch :toggle
    end
  end
end