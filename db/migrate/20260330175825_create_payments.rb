class CreatePayments < ActiveRecord::Migration[8.1]
  def change
    create_table :payments do |t|
      t.references :order, null: false, foreign_key: true
      t.string :provider, null: false
      t.string :provider_customer_id
      t.string :provider_payment_id
      t.decimal :amount, precision: 12, scale: 2, null: false
      t.string :status, null: false
      t.jsonb :raw_response

      t.timestamps
    end

    add_index :payments, :provider_payment_id
  end
end
