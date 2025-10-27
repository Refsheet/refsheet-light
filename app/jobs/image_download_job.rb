class ImageDownloadJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: 10.seconds, attempts: 5

  def perform(character_id:, guid: nil, image_url:, title: nil, caption: nil, nsfw: false, hidden: false, source_url: nil, background_color: nil)
    return if image_url.blank?

    character = Character.find(character_id)

    # Download the image
    require 'open-uri'
    downloaded_file = URI.open(image_url)

    # Create image record
    image = character.images.create!(
      title: title,
      guid: guid,
      caption: caption,
      nsfw: nsfw,
      hidden: hidden,
      source_url: source_url,
      background_color: background_color
    )

    # For ActiveStorage:
    image.upload.attach(
      io: downloaded_file,
      filename: File.basename(image_url)
    )

    Rails.logger.info "Image #{image.id} downloaded for character #{character_id}"
  end
end
