class SessionController < ApplicationController
  def new
    # Render login form
  end

  def create
    user = User.find_by(email: params[:username]) || User.find_by(username: params[:username])

    if user && user.authenticate(params[:password])
      session[:user_id] = user.id
      redirect_to root_path, notice: t('session.login.success')
    else
      flash.now[:alert] = t('session.login.failure')
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    session[:user_id] = nil
    redirect_to root_path, notice: t('session.logout.success')
  end
end
