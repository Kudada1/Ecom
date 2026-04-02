Rails.application.routes.draw do
  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)
  devise_for :users

  root "storefront#index"

  resources :storefront, only: %i[index show], path: "products"
  resources :categories, only: :show, param: :slug
  resources :orders, only: %i[index show] do
    post :pay, on: :member
  end
  resource :checkout, only: %i[show create], controller: :checkout
  get "payment/success", to: "payments#success", as: :payment_success
  resource :cart, only: :show, controller: :cart do
    post :add_item
    patch :update_item
    delete :remove_item
  end
  get "pages/:id", to: "pages#show", as: :page

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end
