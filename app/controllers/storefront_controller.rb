class StorefrontController < ApplicationController
  # Controller for the storefront product listing and search
  def index
    @categories = Category.joins(:products).merge(Product.active).distinct.order(:name)
    @query = params[:q].to_s.strip
    @selected_category_id = params[:category_id]

    @products = Product.active.with_attached_image.includes(:category).order(:name)
    if @query.present?
      @products = @products.where("products.name ILIKE :term OR products.description ILIKE :term", term: "%#{@query}%")
    end
    @products = @products.where(category_id: @selected_category_id) if @selected_category_id.present?
    @products = @products.where("stock_quantity > 0") if params[:in_stock] == "1"

    min_price = decimal_param(:min_price)
    max_price = decimal_param(:max_price)
    @products = @products.where("price >= ?", min_price) if min_price
    @products = @products.where("price <= ?", max_price) if max_price
  end

  def show
    @product = Product.active.with_attached_image.includes(:category).find(params[:id])
  end

  private

  def decimal_param(key)
    return nil if params[key].blank?

    BigDecimal(params[key])
  rescue ArgumentError
    nil
  end
end
