class AddAvatarToUsers < ActiveRecord::Migration[5.0]
  def change
    change_table :users do |t|
      # paperclip no longer compatible with rails 7 so manual column name go brr
      t.string   :avatar_file_name
      t.string   :avatar_content_type
      t.bigint   :avatar_file_size
      t.datetime :avatar_updated_at
    end
  end
end
