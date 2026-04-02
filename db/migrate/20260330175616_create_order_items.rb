class CreateOrderItems < ActiveRecord::Migration[8.1]
  def change
    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.string :product_name, null: false
      t.string :sku, null: false
      t.integer :quantity, null: false
      t.decimal :unit_price, precision: 10, scale: 2, null: false
      t.decimal :line_subtotal, precision: 12, scale: 2, null: false
      t.decimal :gst_amount, precision: 12, scale: 2, null: false, default: 0
      t.decimal :pst_amount, precision: 12, scale: 2, null: false, default: 0
      t.decimal :hst_amount, precision: 12, scale: 2, null: false, default: 0
      t.decimal :line_total, precision: 12, scale: 2, null: false

      t.timestamps
    end
  end
end
