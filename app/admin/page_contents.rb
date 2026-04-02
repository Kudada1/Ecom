ActiveAdmin.register PageContent do
  permit_params :key, :title, :body, :published

  index do
    selectable_column
    id_column
    column :key
    column :title
    column :published
    column :updated_at
    actions
  end

  filter :key
  filter :published

  form do |f|
    f.inputs do
      f.input :key, as: :select, collection: PageContent::PAGE_KEYS
      f.input :title
      f.input :body
      f.input :published
    end
    f.actions
  end
end
