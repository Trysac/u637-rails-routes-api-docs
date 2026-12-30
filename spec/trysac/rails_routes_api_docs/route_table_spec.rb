# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::RailsRoutesApiDocs::RouteTable do
  let(:paths) { shop.openapi["paths"] }

  def table(&)
    routes = ActionDispatch::Routing::RouteSet.new
    routes.draw(&)
    described_class.new(routes).endpoints.map { |endpoint| [endpoint.verb, endpoint.path, endpoint.name] }
  end

  it "gives /users and /users/{id} with get for resources :users, only: [:index, :show]" do
    endpoints = table { resources :users, only: %i[index show] }

    expect(endpoints).to eq([["get", "/users", "users#index"], ["get", "/users/{id}", "users#show"]])
  end

  it "never shows (.:format)" do
    expect(paths.keys.grep(/format|[(:*]/)).to be_empty
  end

  it "gives one path with an optional segment and one without it" do
    expect(paths.keys.grep(/reports/)).to eq(["/reports", "/reports/{year}"])
  end

  it "keeps every combination of nested optional segments" do
    endpoints = table { get "posts(/:year(/:month))", to: "posts#index" }

    expect(endpoints.map { |_, path| path }).to eq(["/posts", "/posts/{year}", "/posts/{year}/{month}"])
  end

  it "writes a glob as a parameter" do
    expect(paths["/files/{path}"].keys).to eq(["get"])
  end

  it "lists each method of a route that accepts several, and five for via: :all" do
    expect(paths["/search"].keys).to eq(%w[get post])
    expect(paths["/ping"].keys).to eq(%w[get put post delete patch])
  end

  it "keeps the first of two routes that answer the same request" do
    endpoints = table do
      get "a", to: "first#index"
      get "a", to: "second#index"
    end

    expect(endpoints).to eq([["get", "/a", "first#index"]])
  end

  it "writes the root as /" do
    expect(table { root to: "home#index" }).to eq([["get", "/", "home#index"]])
  end

  it "leaves out engines, redirects, Rack applications and the routes of Rails" do
    expect(paths.keys.grep(%r{old|rack|back_office|\A/up|/rails/})).to be_empty
  end

  it "leaves out a route under /rails/" do
    expect(table { get "rails/info", to: "info#index" }).to be_empty
  end
end
