require "test_helper"

# Функції 3, 6, 7: кошик, вибір доставки, оплата
class ShoppingTest < ActionDispatch::IntegrationTest
  test "гість додає товар у кошик, а після входу кошик зберігається" do
    post cart_items_path, params: { product_size_id: product_sizes(:dress_56).id, quantity: 2 }
    assert_redirected_to cart_path
    follow_redirect!
    assert_select ".cart-item", 1
    assert_select ".cart-link .badge", "2"

    post session_path, params: { email_address: users(:customer).email_address, password: "password" }
    assert_equal 2, users(:customer).cart.items_count
  end

  test "зміна кількості та видалення з кошика" do
    post cart_items_path, params: { product_size_id: product_sizes(:dress_56).id }
    item = CartItem.last

    patch cart_item_path(item), params: { quantity: 3 }
    assert_equal 3, item.reload.quantity

    patch cart_item_path(item), params: { quantity: 10 }
    follow_redirect!
    assert_select ".alert-danger", /перевищує наявність/

    delete cart_item_path(item)
    assert_not CartItem.exists?(item.id)
  end

  test "оформлення вимагає входу" do
    get new_order_path
    assert_redirected_to new_session_path
  end

  test "повний сценарій: кошик → доставка → оплата карткою" do
    user = users(:customer)
    sign_in_as user
    post cart_items_path, params: { product_size_id: product_sizes(:sneaker_46).id }

    get new_order_path
    assert_response :success
    assert_select ".delivery-option", 2

    post orders_path, params: { order: { recipient_name: "Олена Коваль", phone: "+380671112233", city: "Львів",
                                         address: "Відділення №12", delivery_method_id: delivery_methods(:np_branch).id,
                                         payment_method: "card" } }
    order = user.orders.last
    assert_redirected_to new_order_payment_path(order)
    assert_equal 2200 + 80, order.total
    assert_equal 4, product_sizes(:sneaker_46).reload.stock

    post order_payment_path(order), params: { card: { number: "4000 0000 0000 0002", expiry: "12/30", cvv: "123", holder: "OLENA" } }
    assert_response :unprocessable_entity
    assert_select ".alert-danger", /Недостатньо коштів/

    post order_payment_path(order), params: { card: { number: "4242 4242 4242 4242", expiry: "12/30", cvv: "123", holder: "OLENA" } }
    assert_redirected_to order_path(order)
    assert order.reload.paid?
    assert_equal 2, order.payments.count
  end

  test "самовивіз безкоштовний, накладений платіж без оплати онлайн" do
    sign_in_as users(:customer)
    post cart_items_path, params: { product_size_id: product_sizes(:dress_56).id }
    post orders_path, params: { order: { recipient_name: "Олена", phone: "+380671112233", city: "Івано-Франківськ",
                                         address: "магазин", delivery_method_id: delivery_methods(:pickup).id,
                                         payment_method: "cash_on_delivery" } }
    order = Order.last
    assert_redirected_to order_path(order)
    assert_equal 0, order.delivery_cost
    assert order.processing?
  end

  test "чуже замовлення недоступне" do
    sign_in_as users(:customer)
    post cart_items_path, params: { product_size_id: product_sizes(:dress_56).id }
    post orders_path, params: { order: { recipient_name: "Олена", phone: "+380671112233", city: "Київ",
                                         address: "Відділення 1", delivery_method_id: delivery_methods(:np_branch).id,
                                         payment_method: "card" } }
    order = Order.last
    sign_out
    sign_in_as users(:other)
    get order_path(order)
    assert_response :not_found
  end
end
