class CategoriesController < ApplicationController
  def show
    @category = Category.find_by!(slug: params[:slug])
    @products = @category.products.active.with_attached_image.order(:name)
  end
end
