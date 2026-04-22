require "test_helper"

class AdminOrdersTest < ActionDispatch::IntegrationTest
  test "admin orders index shows customer order summary details" do
    sign_in admin_users(:one)

    get admin_orders_path

    assert_response :success
    assert_match orders(:one).user.email, response.body
    assert_match order_items(:one).product_name, response.body
    assert_match format("%.2f", orders(:one).gst_amount), response.body
    assert_match format("%.2f", orders(:one).total_amount), response.body
  end

  test "guest is redirected from admin orders index" do
    get admin_orders_path

    assert_redirected_to new_admin_user_session_path
  end
end