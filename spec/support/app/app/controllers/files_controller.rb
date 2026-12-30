# frozen_string_literal: true

# A controller with an action from a concern.
class FilesController < ActionController::Base
  include Searchable

  # Another class with a method of the same name.
  class Folder
    # Not an action.
    def show; end
  end

  # Downloads a file.
  def show; end

  # Answers when the service is alive.
  def ping; end
end
