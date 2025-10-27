class SettingsController < ApplicationController
  before_action :require_login
  layout "settings"

  def index
    # Settings page placeholder
  end
end
