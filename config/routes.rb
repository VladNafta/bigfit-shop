Rails.application.routes.draw do
  root "pages#home"
  get "about", to: "pages#about"
  get "size-guide", to: "pages#size_guide", as: :size_guide

  # Реєстрація, вхід, профіль
  resource :registration, only: %i[new create]
  resource :session, only: %i[new create destroy]
  resource :account, only: %i[show update]

  # Каталог і відгуки
  resources :products, only: %i[index show] do
    resources :reviews, only: %i[create destroy]
  end

  # Кошик
  resource :cart, only: :show
  resources :cart_items, only: %i[create update destroy]

  # Оформлення замовлення, доставка та оплата
  resources :orders, only: %i[index show new create] do
    resource :payment, only: %i[new create]
  end

  # Зворотний зв'язок
  resources :contact_messages, only: %i[new create]

  # Панель адміністратора
  namespace :admin do
    root "dashboard#index"
    resources :products, except: :show
    resources :categories, except: :show
    resources :orders, only: %i[index show update]
    resources :contact_messages, only: %i[index show update]
    resources :reviews, only: %i[index destroy]
    resources :delivery_methods, only: %i[index edit update]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
