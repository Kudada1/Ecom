class CreateAddresses < ActiveRecord::Migration[8.1]
  def change
    create_table :addresses do |t|
      t.references :user, null: false, foreign_key: true
      t.references :province, null: false, foreign_key: true
      t.string :line1, null: false
      t.string :line2
      t.string :city, null: false
      t.string :postal_code, null: false

      t.timestamps
    end
  end
end
