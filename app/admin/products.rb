ActiveAdmin.register Product do
  # Admin interface for managing products with image uploads
  permit_params :name, :description, :sku, :price, :stock_quantity, :active, :category_id, :image

  includes :category

  controller do
    def scoped_collection
      super.includes(:category, image_attachment: :blob)
    end
  end

  index do
    selectable_column
    id_column
    column :image do |product|
      if product.image.attached?
        image_tag product.image, alt: product.name, class: "rounded", style: "max-width: 80px; max-height: 80px;"
      end
    end
    column :name
    column :sku
    column :category
    column :price
    column :stock_quantity
    column :active
    actions
  end

  filter :name
  filter :sku
  filter :category
  filter :active

  show do
    attributes_table do
      row :id
      row :image do |product|
        if product.image.attached?
          image_tag product.image, alt: product.name, class: "rounded", style: "max-width: 240px; max-height: 240px;"
        else
          status_tag "No image"
        end
      end
      row :name
      row :description
      row :sku
      row :price
      row :stock_quantity
      row :active
      row :category
      row :created_at
      row :updated_at
    end
  end

  form do |f|
    f.inputs do
      if f.object.image.attached?
        div class: "mb-3" do
          image_tag f.object.image, alt: f.object.name, class: "rounded", style: "max-width: 160px; max-height: 160px;"
        end
      end
      f.input :name
      f.input :description
      f.input :sku
      f.input :price
      f.input :stock_quantity
      f.input :active
      f.input :category
      f.input :image, as: :file, hint: (f.object.image.attached? ? "Upload a new file to replace the current image." : "")
    end
    f.actions
  end
end
