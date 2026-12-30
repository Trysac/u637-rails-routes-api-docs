# frozen_string_literal: true

# @schema User {id: Integer, name: String?}
class UsersController < ActionController::Base
  # Lists users.
  #
  # The newest user is first.
  #
  # @param page [Integer] page number
  # @response 200 [Array<User>] one page of users
  def index; end

  # @response 200 [User] the user
  # @response 404 not found
  def show; end

  # Changes a user.
  # @param id [Integer] the number of the user
  # @response 200 [User] the user
  def update; end
end
