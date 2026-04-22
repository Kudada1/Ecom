class StripeCheckoutService
  # Service for creating Stripe checkout sessions for orders
  def initialize(order:, user:)
    @order = order
    @user = user
  end

  def create_session(success_url:, cancel_url:)
    Stripe::Checkout::Session.create(
      mode: "payment",
      customer_email: @user.email,
      customer_creation: "always",
      success_url: success_url,
      cancel_url: cancel_url,
      line_items: line_items,
      metadata: {
        order_id: @order.id,
        user_id: @user.id
      },
      payment_intent_data: {
        statement_descriptor: statement_descriptor
      }
    )
  end

  private

  def line_items
    @order.order_items.map do |item|
      {
        quantity: item.quantity,
        price_data: {
          currency: currency,
          unit_amount: cents(item.unit_price),
          product_data: {
            name: item.product_name,
            description: "SKU: #{item.sku}"
          }
        }
      }
    end
  end

  def currency
    ENV.fetch("STRIPE_CURRENCY", "cad").downcase
  end

  def statement_descriptor
    descriptor = ENV.fetch("STRIPE_STATEMENT_DESCRIPTOR", "CART").to_s.upcase
    descriptor.gsub(/[^A-Z0-9 ]/, "")[0, 22]
  end

  def cents(amount)
    (BigDecimal(amount.to_s) * 100).to_i
  end
end
