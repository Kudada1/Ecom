class CartController < ApplicationController
  # Controller for managing user shopping cart
  before_action :authenticate_user!

  def show
    @cart = current_cart
    @cart_items = @cart.cart_items.includes(:product).order(created_at: :asc)
  end

  def add_item
    product = Product.active.find(params[:product_id])
    quantity = [params.fetch(:quantity, 1).to_i, 1].max
    item = current_cart.cart_items.find_or_initialize_by(product: product)
    item.unit_price ||= product.price
    item.quantity = item.new_record? ? quantity : item.quantity + quantity

    if item.save
      redirect_to cart_path, notice: "Item added to your cart."
    else
      redirect_to storefront_path(product), alert: item.errors.full_messages.to_sentence
    end
  end

  def update_item
    item = current_cart.cart_items.find(params[:cart_item_id])
    quantity = params[:quantity].to_i

    if quantity.positive? && item.update(quantity: quantity)
      redirect_to cart_path, notice: "Quantity updated."
    else
      redirect_to cart_path, alert: "Quantity must be greater than 0."
    end
  end

  def remove_item
    item = current_cart.cart_items.find(params[:cart_item_id])
    item.destroy
    redirect_to cart_path, notice: "Item removed from cart."
  end

  private

  def current_cart
    current_user.cart || current_user.create_cart!
  end
end
