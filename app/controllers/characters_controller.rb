class CharactersController < ApplicationController
  before_action :require_login, except: [:show]
  before_action :set_user, only: [:show, :edit, :update, :destroy]
  before_action :set_character, only: [:show, :edit, :update, :destroy]
  after_action :verify_authorized, except: [:import]

  def new
    @character = current_user.characters.build
    authorize @character
  end

  def create
    @character = current_user.characters.build(character_params)
    authorize @character

    if @character.save
      redirect_to character_path(username: current_user.username, slug: @character.slug),
                  notice: t('characters.create.success', name: @character.name)
    else
      flash.now[:alert] = t('characters.create.failure')
      render :new, status: :unprocessable_entity
    end
  end

  def new_import
    authorize Character.new(user: current_user), :import?
  end

  def import
    authorize Character.new(user: current_user), :import?

    username = params[:username]
    character_slug = params[:character]

    if username.blank? || character_slug.blank?
      flash[:alert] = t('characters.import.username_required')
      redirect_to root_path and return
    end

    # Queue the job
    CharacterImportJob.perform_later(
      user_id: current_user.id,
      username: username,
      character_slug: character_slug
    )

    flash[:notice] = t('characters.import.started')
    redirect_to root_path
  end

  def show
    authorize @character
  end

  def edit
    authorize @character
  end

  def update
    authorize @character

    if @character.update(character_params)
      redirect_to character_path(username: @user.username, slug: @character.slug),
                  notice: t('characters.update.success', name: @character.name)
    else
      flash.now[:alert] = t('characters.update.failure')
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @character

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
