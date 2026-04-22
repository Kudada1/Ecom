class CheckoutController < ApplicationController
  # Controller for handling the checkout process with cart and payment integration
  before_action :authenticate_user!
  before_action :set_cart

  def show
    load_checkout_dependencies
    @checkout_values = default_checkout_values.merge(checkout_params.to_h.symbolize_keys)
    @invoice = build_invoice(selected_province_for_invoice(@checkout_values))
  end

  def create
    address_data = resolved_address_data
    province = Province.find(address_data[:province_id])
    invoice = build_invoice(province)

    order = nil
    ActiveRecord::Base.transaction do
      order = current_user.orders.create!(
        province: province,
        address_line1: address_data[:line1].presence || "",
        address_line2: address_data[:line2].presence || "",
        city: address_data[:city].presence || "",
        postal_code: address_data[:postal_code].presence || "",
        subtotal: invoice[:subtotal],
        gst_amount: invoice[:gst_amount],
        pst_amount: invoice[:pst_amount],
        hst_amount: invoice[:hst_amount],
        total_tax: invoice[:total_tax],
        total_amount: invoice[:total_amount],
        status: :unpaid
      )

      @cart_items.each do |item|
        line_subtotal = money_round(BigDecimal(item.unit_price.to_s) * item.quantity)
        line_gst = money_round(line_subtotal * province.gst_rate)
        line_pst = money_round(line_subtotal * province.pst_rate)
        line_hst = money_round(line_subtotal * province.hst_rate)
        line_total = money_round(line_subtotal + line_gst + line_pst + line_hst)

        order.order_items.create!(
          product: item.product,
          product_name: item.product.name,
          sku: item.product.sku,
          quantity: item.quantity,
          unit_price: item.unit_price,
          line_subtotal: line_subtotal,
          gst_amount: line_gst,
          pst_amount: line_pst,
          hst_amount: line_hst,
          line_total: line_total
        )
      end

      persist_customer_details(address_data)
      persist_address_for_user(address_data)
    end

    success_base_url = payment_success_url(order_id: order.id)
    success_url = "#{success_base_url}#{success_base_url.include?("?") ? "&" : "?"}session_id={CHECKOUT_SESSION_ID}"

    session = StripeCheckoutService.new(order: order, user: current_user).create_session(
      success_url: success_url,
      cancel_url: order_url(order)
    )

    redirect_to session.url, allow_other_host: true
  rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotFound, Stripe::StripeError => e
    load_checkout_dependencies
    @checkout_values = checkout_params.to_h.symbolize_keys
    @invoice = build_invoice(selected_province_for_invoice(@checkout_values))
    flash.now[:alert] = e.message
    render :show, status: :unprocessable_entity
  end

  private

  def set_cart
    @cart = current_user.cart || current_user.create_cart!
    @cart_items = @cart.cart_items.includes(:product).order(created_at: :asc)

    return if @cart_items.any?

    redirect_to cart_path, alert: "Your cart is empty."
  end

  def load_checkout_dependencies
    @saved_addresses = current_user.addresses.includes(:province).order(created_at: :desc)
    @provinces = Province.order(:name)
  end

  def checkout_params
    params.fetch(:checkout, {}).permit(
      :existing_address_id,
      :save_address,
      :line1,
      :line2,
      :city,
      :postal_code,
      :province_id
    )
  end

  def resolved_address_data
    existing_address_id = checkout_params[:existing_address_id].presence
    if existing_address_id
      address = current_user.addresses.find(existing_address_id)
      return {
        line1: address.line1,
        line2: address.line2,
        city: address.city,
        postal_code: address.postal_code,
        province_id: address.province_id
      }
    end

    address_attributes = {
      line1: checkout_params[:line1].to_s.strip,
      line2: checkout_params[:line2].to_s.strip,
      city: checkout_params[:city].to_s.strip,
      postal_code: checkout_params[:postal_code].to_s.strip,
      province_id: checkout_params[:province_id]
    }

    validate_checkout_address!(address_attributes)

    address_attributes
  end

  def selected_province_for_invoice(values)
    existing_address_id = values[:existing_address_id].presence
    if existing_address_id
      return current_user.addresses.find_by(id: existing_address_id)&.province
    end

    province_id = values[:province_id].presence
    return Province.find_by(id: province_id) if province_id

    return current_user.province if current_user.province_id.present?

    current_user.addresses.order(created_at: :desc).first&.province
  end

  def default_checkout_values
    address = current_user.addresses.order(created_at: :desc).first
    if address
      return {
        line1: address.line1,
        line2: address.line2,
        city: address.city,
        postal_code: address.postal_code,
        province_id: address.province_id
      }
    end

    {
      line1: current_user.address_line1,
      line2: current_user.address_line2,
      city: current_user.city,
      postal_code: current_user.postal_code,
      province_id: current_user.province_id
    }
  end

  def build_invoice(province)
    subtotal = money_round(
      @cart_items.sum { |item| BigDecimal(item.unit_price.to_s) * item.quantity }
    )

    gst_amount = money_round(subtotal * (province&.gst_rate || 0))
    pst_amount = money_round(subtotal * (province&.pst_rate || 0))
    hst_amount = money_round(subtotal * (province&.hst_rate || 0))
    total_tax = money_round(gst_amount + pst_amount + hst_amount)
    total_amount = money_round(subtotal + total_tax)

    {
      subtotal: subtotal,
      gst_amount: gst_amount,
      pst_amount: pst_amount,
      hst_amount: hst_amount,
      total_tax: total_tax,
      total_amount: total_amount
    }
  end

  def persist_address_for_user(address_data)
    return unless checkout_params[:save_address] == "1"
    return unless [address_data[:line1], address_data[:city], address_data[:postal_code]].all?(&:present?)

    exists = current_user.addresses.exists?(
      line1: address_data[:line1],
      line2: address_data[:line2],
      city: address_data[:city],
      postal_code: address_data[:postal_code],
      province_id: address_data[:province_id]
    )
    return if exists

    current_user.addresses.create!(address_data)
  end

  def validate_checkout_address!(address_attributes)
    validator = Address.new(address_attributes.merge(user: current_user))

    if address_attributes[:province_id].blank?
      validator.errors.add(:province, "must be selected")
      raise ActiveRecord::RecordInvalid.new(validator)
    end

    if [address_attributes[:line1], address_attributes[:city], address_attributes[:postal_code]].any?(&:present?)
      raise ActiveRecord::RecordInvalid.new(validator) unless validator.valid?
    end
  end

  def persist_customer_details(address_data)
    current_user.update!(
      address_line1: address_data[:line1].presence,
      address_line2: address_data[:line2].presence,
      city: address_data[:city].presence,
      postal_code: address_data[:postal_code].presence,
      province_id: address_data[:province_id]
    )
  end

  def money_round(value)
    BigDecimal(value.to_s).round(2)
  end
end
