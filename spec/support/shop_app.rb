# frozen_string_literal: true

ENV["RAILS_ENV"] = "test"

require "logger"
require "rails"
require "action_controller/railtie"
require "trysac/rails_routes_api_docs"

# A mounted engine, whose routes are not part of the application.
class BackOffice < Rails::Engine
  isolate_namespace BackOffice
end

# A small Rails application. Its controllers are in `spec/support/app`.
class ShopApp < Rails::Application
  config.load_defaults 8.1
  config.root = File.expand_path("app", __dir__)
  config.eager_load = false
  config.secret_key_base = "only-for-the-specs"
  config.logger = Logger.new(nil)
  config.hosts.clear

  routes.append do
    resources :users, only: %i[index show update]
    get "files/*path", to: "files#show"
    get "reports(/:year)", to: "reports#index"
    match "ping", to: "files#ping", via: :all
    match "search", to: "files#search", via: %i[get post]
    namespace(:admin) { resources :users, only: :index }
    get "pages/about", to: "pages#about"
    get "missing", to: "missing#index"
    get "old", to: redirect("/users")
    get "rack", to: ->(_env) { [200, {}, ["ok"]] }
    get "up", to: "rails/health#show"
    mount BackOffice => "/back_office"
  end
end

ShopApp.initialize!
