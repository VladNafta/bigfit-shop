require "test_helper"

class OrderTest < ActiveSupport::TestCase
  setup do
    @user = users(:customer)
    @cart = @user.create_cart!
    @attrs = { recipient_name: "Олена Коваль", phone: "+380671112233", city: "Львів",
               address: "Відділення №5", delivery_method_id: delivery_methods(:np_branch).id, payment_method: "card" }
  end

  test "замовлення з кошика списує залишки і очищає кошик" do
    @cart.add(product_sizes(:dress_56), 2)

    order = Order.place_from_cart(@cart, user: @user, attributes: @attrs)

    assert order.persisted?
    assert_match(/\ABF-\d{6}-\d{4}\z/, order.number)
    assert_equal 1, product_sizes(:dress_56).reload.stock
    assert @cart.reload.empty?
    assert order.pending_payment?
  end

  test "до суми додається вартість доставки" do
    @cart.add(product_sizes(:dress_56))
    order = Order.place_from_cart(@cart, user: @user, attributes: @attrs)
    assert_equal 1500, order.items_total
    assert_equal 80, order.delivery_cost
    assert_equal 1580, order.total
  end

  test "доставка безкоштовна, якщо сума більша за поріг" do
    @cart.add(product_sizes(:dress_56), 2) # 3000 грн > 2500
    order = Order.place_from_cart(@cart, user: @user, attributes: @attrs)
    assert_equal 0, order.delivery_cost
    assert_equal 3000, order.total
  end

  test "накладений платіж одразу передає замовлення в обробку" do
    @cart.add(product_sizes(:sneaker_46))
    order = Order.place_from_cart(@cart, user: @user, attributes: @attrs.merge(payment_method: "cash_on_delivery"))
    assert order.processing?
    assert_not order.payable?
  end

  test "замовлення не створюється, якщо товар закінчився" do
    @cart.add(product_sizes(:dress_56), 3)
    product_sizes(:dress_56).update!(stock: 1) # хтось встиг купити раніше

    order = Order.place_from_cart(@cart, user: @user, attributes: @attrs)

    assert_not order.persisted?
    assert_match(/на складі лише 1/, order.errors[:base].first)
    assert_equal 1, product_sizes(:dress_56).reload.stock, "залишок не змінюється"
    assert_not @cart.reload.empty?
  end

  test "замовлення з порожнього кошика неможливе" do
    order = Order.place_from_cart(@cart, user: @user, attributes: @attrs)
    assert_not order.persisted?
    assert_includes order.errors[:base], "Кошик порожній"
  end

  test "телефон отримувача перевіряється" do
    @cart.add(product_sizes(:dress_56))
    order = Order.place_from_cart(@cart, user: @user, attributes: @attrs.merge(phone: "067"))
    assert_not order.persisted?
    assert order.errors[:phone].any?
  end
end
