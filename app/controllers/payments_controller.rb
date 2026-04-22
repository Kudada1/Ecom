class PaymentsController < ApplicationController
  # Controller for handling Stripe payment success and webhooks
  before_action :authenticate_user!

  def success
    order = current_user.orders.find(params[:order_id])
    session_id = params[:session_id]

    if session_id.blank?
      redirect_to order_path(order), alert: "Missing Stripe session ID."
      return
    end

    session = Stripe::Checkout::Session.retrieve(
      { id: session_id, expand: ["payment_intent"] }
    )

    if session.metadata["order_id"].to_s != order.id.to_s
      redirect_to order_path(order), alert: "Payment does not match this order."
      return
    end

    if session.payment_status == "paid"
      payment_intent_id = session.payment_intent.respond_to?(:id) ? session.payment_intent.id : session.payment_intent

      order.update!(
        status: :paid,
        paid_at: Time.current,
        stripe_customer_id: session.customer,
        stripe_payment_intent_id: payment_intent_id
      )

      order.payments.create!(
        provider: "stripe",
        provider_customer_id: session.customer,
        provider_payment_id: payment_intent_id,
        amount: order.total_amount,
        status: "paid",
        raw_response: session.to_hash
      )

      current_user.cart&.cart_items&.destroy_all

      redirect_to order_path(order), notice: "Payment confirmed. Your order is now paid."
    else
      redirect_to order_path(order), alert: "Payment not completed yet."
    end
  rescue Stripe::StripeError => e
    redirect_to order_path(order), alert: "Stripe error: #{e.message}"
  rescue ActiveRecord::RecordNotFound
    redirect_to orders_path, alert: "Order not found."
  end
end
