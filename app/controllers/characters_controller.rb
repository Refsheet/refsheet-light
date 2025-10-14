class CharactersController < ApplicationController
  before_action :require_login, except: [:show]
  before_action :set_user, only: [:show, :edit, :update, :destroy]
  before_action :set_character, only: [:show, :edit, :update, :destroy]
  before_action :verify_ownership, only: [:edit, :update, :destroy]

  def new
    @character = current_user.characters.build
  end

  def create
    @character = current_user.characters.build(character_params)

    if @character.save
      redirect_to character_path(username: current_user.username, slug: @character.slug),
                  notice: t('characters.create.success', name: @character.name)
    else
      flash.now[:alert] = t('characters.create.failure')
      render :new, status: :unprocessable_entity
    end
  end

  def show
    # TODO: Implement character show page
  end

  def edit
    # Renders the edit form
  end

  def update
    if @character.update(character_params)
      redirect_to character_path(username: @user.username, slug: @character.slug),
                  notice: t('characters.update.success', name: @character.name)
    else
      flash.now[:alert] = t('characters.update.failure')
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    name = @character.name
    @character.destroy
    redirect_to root_path, notice: t('characters.destroy.success', name: name)
  end

  private

  def set_user
    @user = User.lookup!(params[:username])
  end

  def set_character
    @character = @user.characters.lookup!(params[:slug])
  end

  def verify_ownership
    unless @character.managed_by?(current_user)
      redirect_to root_path, alert: t('characters.unauthorized')
    end
  end

  def character_params
    params.require(:character).permit(
      :name,
      :shortcode,
      :species,
      :gender,
      :height,
      :weight,
      :body_type,
      :personality,
      :profile,
      :likes,
      :dislikes,
      :special_notes,
      :nsfw,
      :hidden
    )
  end
end
