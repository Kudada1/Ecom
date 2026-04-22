class ApplicationController < ActionController::Base
  # Base controller with navigation helpers and cart functionality
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :nav_categories, :cart_items_count

  def nav_categories
    Category
      .joins(:products)
      .merge(Product.active)
      .distinct
      .order(:name)
  end

  def cart_items_count
    return 0 unless user_signed_in? && current_user.cart

    current_user.cart.cart_items.sum(:quantity)
  end
end
