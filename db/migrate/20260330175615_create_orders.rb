class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.references :province, null: false, foreign_key: true
      t.string :address_line1, null: false
      t.string :address_line2
      t.string :city, null: false
      t.string :postal_code, null: false
      t.integer :status, null: false, default: 0
      t.decimal :subtotal, precision: 12, scale: 2, null: false, default: 0
      t.decimal :gst_amount, precision: 12, scale: 2, null: false, default: 0
      t.decimal :pst_amount, precision: 12, scale: 2, null: false, default: 0
      t.decimal :hst_amount, precision: 12, scale: 2, null: false, default: 0
      t.decimal :total_tax, precision: 12, scale: 2, null: false, default: 0
      t.decimal :total_amount, precision: 12, scale: 2, null: false, default: 0
      t.string :stripe_customer_id
      t.string :stripe_payment_intent_id
      t.datetime :paid_at

      t.timestamps
    end
  end
end
