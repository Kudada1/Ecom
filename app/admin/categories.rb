ActiveAdmin.register Category do
  # Admin interface for managing product categories
  permit_params :name, :slug

  index download_links: [:csv] do
    selectable_column
    id_column
    column :name
    column :slug
    actions
  end
end
