class CharacterImportJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: 5.seconds, attempts: 3

  def perform(user_id:, username:, character_slug:)
    user = User.find(user_id)

    # Download character data from refsheet.net
    require 'net/http'
    require 'json'

    url = URI("https://refsheet.net/#{username}/#{character_slug}.json")
    response = Net::HTTP.get_response(url)

    unless response.is_a?(Net::HTTPSuccess)
      raise "Failed to fetch character data: #{response.message}"
    end

    remote_data = JSON.parse(response.body)

    # Create new character record
    character = user.characters.create!(
      name: remote_data['name'],
      shortcode: remote_data['shortcode'],
      species: remote_data['species'],
      gender: remote_data['gender'],
      height: remote_data['height'],
      weight: remote_data['weight'],
      body_type: remote_data['body_type'],
      personality: remote_data['personality'],
      profile: remote_data['profile'],
      likes: remote_data['likes'],
      dislikes: remote_data['dislikes'],
      special_notes: remote_data['special_notes'],
      nsfw: remote_data['nsfw'] || false,
      hidden: false,
      version: remote_data['version'] || 1,
      guid: remote_data['id']
    )

    # Prefer V2 covers if attached.
    if remote_data['cover_image'].present? and remote_data['cover_image']['isAttached']
      url = remote_data['cover_image']['url']['xlarge']
      image = URI.open(url)
      character.cover_image.attach(
        io: image,
        filename: File.basename(url)
      )
    elsif remote_data['featured_image'].present?
      url = remote_data['featured_image']['url']
      image = URI.open(url)
      character.cover_image.attach(
        io: image,
        filename: File.basename(url)
      )
    end

    # Prefer V2 avatars if attached.
    if remote_data['avatar'].present? and remote_data['avatar']['isAttached']
      url = remote_data['avatar']['url']['large']
      image = URI.open(url)
      character.avatar.attach(
        io: image,
        filename: File.basename(url)
      )
    elsif remote_data['profile_image'].present?
      url = remote_data['profile_image']['url']
      image = URI.open(url)
      character.avatar.attach(
        io: image,
        filename: File.basename(url)
      )
    end

    # Load Custom Attributes
    if remote_data['custom_attributes'].is_a?(Array)
      character.custom_attributes = remote_data['custom_attributes']
    end

    # Load Swatches
    if remote_data['swatches'].is_a?(Array)
      remote_data['swatches'].each_with_index do |swatch, i|
        character.swatches.create!(
          row_order: i,
          guid: swatch['id'],
          name: swatch['name'],
          color: swatch['color'],
          notes: swatch['notes']
        )
      end
    end

    # Load Color Scheme
    if remote_data['color_scheme'].present?
      character.color_scheme = ColorScheme.create!(
        name: remote_data['color_scheme']['name'],
        color_data: remote_data['color_scheme']['color_data']
      )
      character.save!
    end

    # Process images
    if remote_data['images'].present? && remote_data['images'].is_a?(Array)
      remote_data['images'].each do |remote_image|
        ImageDownloadJob.perform_later(
          character_id: character.id,
          guid: remote_image['id'],
          image_url: remote_image['url'],
          title: remote_image['title'],
          caption: remote_image['caption'],
          nsfw: remote_image['nsfw'],
          hidden: remote_image['hidden'],
          source_url: remote_image['source_url'],
          background_color: remote_image['background_color']
        )
      end
    end

    # TODO: Notify user of success (via email, notification system, etc.)
    Rails.logger.info "Character #{character.id} imported successfully for user #{user.id}"
  end

  rescue_from(StandardError) do |exception|
    # TODO: Notify user of failure
    Rails.logger.error "Character import failed: #{exception.message}"
    raise # Re-raise to trigger retry
  end
end
