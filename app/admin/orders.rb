ActiveAdmin.register Order do
  # Admin interface for managing orders
  actions :index, :show, :edit, :update

  permit_params :status

  includes :user, :order_items

  index do
    selectable_column
    id_column
    column :user
    column :status
    column :total_tax
    column :total_amount
    column :created_at
    column "Products" do |order|
      order.order_items.map { |item| "#{item.product_name} (x#{item.quantity})" }.join(", ")
    end
    actions
  end

  filter :user
  filter :status
  filter :created_at

  show do
    attributes_table do
      row :id
      row :user
      row :status
      row :subtotal
      row :gst_amount
      row :pst_amount
      row :hst_amount
      row :total_tax
      row :total_amount
      row :stripe_customer_id
      row :stripe_payment_intent_id
      row :created_at
    end

    panel "Products" do
      table_for order.order_items do
        column :product_name
        column :sku
        column :quantity
        column :unit_price
        column :line_total
      end
    end
  end
end
