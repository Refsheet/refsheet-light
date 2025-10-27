class HomeController < ApplicationController
  before_action :require_login

  def index
    @characters = current_user.characters.order(created_at: :desc)
  end
end
