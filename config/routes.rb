Rails.application.routes.draw do
  devise_for :users
  root "home#top"

  resources :posts, only: [:index, :new, :create, :show, :edit, :update, :destroy] do
    resource :read, only: [:create]
  end

  resources :users, only: [:show]
  resources :stores, only: [:new, :create]
  resource :store_membership, only: [:show, :update]
end
