class CategoriesController < ApplicationController
  # Controller for displaying products by category
  def show
    @category = Category.find_by!(slug: params[:slug])
    @products = @category.products.active.with_attached_image.order(:name)
  end
end
