class ApplicationController < ActionController::Base
  include Pundit::Authorization

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  helper_method :current_user, :logged_in?

  # Error handling
  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
  rescue_from ActionController::ParameterMissing, with: :parameter_missing

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def logged_in?
    current_user.present?
  end

  def require_login
    unless logged_in?
      redirect_to login_path, alert: t('session.authentication_required')
    end
  end

  def store_location
    session[:return_to] = request.fullpath if request.get? && !request.xhr?
  end

  def redirect_back_or_to(default_path, **options)
    redirect_to(session.delete(:return_to) || default_path, **options)
  end

  # Error handlers
  def user_not_authorized(exception)
    policy_name = exception.policy.class.to_s.underscore
    action_name = exception.query.to_s.chomp('?')

    flash[:alert] = t("pundit.#{policy_name}.#{action_name}",
                      default: t('errors.not_authorized'))

    respond_to do |format|
      format.html { redirect_back(fallback_location: root_path) }
      format.json { render json: { error: flash[:alert] }, status: :forbidden }
    end
  end

  def record_not_found(exception)
    @exception = exception
    @record_type = exception.model.underscore.humanize if exception.respond_to?(:model)

    flash.now[:alert] = t('errors.record_not_found',
                          type: @record_type || t('errors.record'),
                          default: t('errors.not_found'))

    respond_to do |format|
      format.html { render 'errors/not_found', status: :not_found, layout: 'application' }
      format.json { render json: { error: flash.now[:alert] }, status: :not_found }
    end
  end

  def parameter_missing(exception)
    @exception = exception

    flash.now[:alert] = t('errors.parameter_missing',
                          parameter: exception.param,
                          default: t('errors.invalid_request'))

    respond_to do |format|
      format.html { render 'errors/bad_request', status: :bad_request, layout: 'application' }
      format.json { render json: { error: flash.now[:alert] }, status: :bad_request }
    end
  end
end
