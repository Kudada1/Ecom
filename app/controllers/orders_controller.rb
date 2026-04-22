class OrdersController < ApplicationController
  # Controller for managing user orders with authentication
  before_action :authenticate_user!

  def index
    @orders = current_user.orders.includes(:order_items).order(created_at: :desc)
  end

  def show
    @order = current_user.orders.includes(order_items: :product).find(params[:id])
  end

  def pay
    order = current_user.orders.includes(:order_items).find(params[:id])

    if order.paid?
      redirect_to order_path(order), notice: "Order is already paid."
      return
    end

    session = StripeCheckoutService.new(order: order, user: current_user).create_session(
      success_url: payment_success_url(order_id: order.id) + "?session_id={CHECKOUT_SESSION_ID}",
      cancel_url: order_url(order)
    )

    redirect_to session.url, allow_other_host: true
  rescue Stripe::StripeError => e
    redirect_to order_path(order), alert: "Stripe error: #{e.message}"
  rescue ActiveRecord::RecordNotFound
    redirect_to orders_path, alert: "Order not found."
  end
end
