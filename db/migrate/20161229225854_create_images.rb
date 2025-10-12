class CreateImages < ActiveRecord::Migration[5.0]
  def change
    create_table :images do |t|
      t.integer :character_id
      t.integer :artist_id
      t.string :caption
      t.string :source_url

      # paperclip no longer compatible with rails 7 so manual column name go brr
      t.string :image_file_name
      t.string :image_content_type
      t.bigint :image_file_size
      t.datetime :image_updated_at

      t.timestamps
    end
  end
end
