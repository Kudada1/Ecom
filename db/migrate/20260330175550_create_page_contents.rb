class CreatePageContents < ActiveRecord::Migration[8.1]
  def change
    create_table :page_contents do |t|
      t.string :key, null: false
      t.string :title, null: false
      t.text :body, null: false
      t.boolean :published, default: true, null: false

      t.timestamps
    end
    add_index :page_contents, :key, unique: true
  end
end
