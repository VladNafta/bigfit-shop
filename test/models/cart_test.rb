require "test_helper"

class CartTest < ActiveSupport::TestCase
  setup { @cart = Cart.create! }

  test "додавання того самого розміру збільшує кількість" do
    @cart.add(product_sizes(:dress_56))
    @cart.add(product_sizes(:dress_56), 2)
    assert_equal 1, @cart.cart_items.count
    assert_equal 3, @cart.items_count
  end

  test "не можна покласти більше, ніж є на складі" do
    item = @cart.add(product_sizes(:dress_56), 5)
    assert_not item.persisted?
    assert item.errors[:quantity].any?
  end

  test "сума кошика рахується за поточними цінами" do
    @cart.add(product_sizes(:dress_56), 2)
    @cart.add(product_sizes(:sneaker_46))
    assert_equal 1500 * 2 + 2200, @cart.total
  end

  test "гостьовий кошик переноситься у кошик користувача" do
    @cart.add(product_sizes(:sneaker_46), 2)
    user_cart = users(:customer).create_cart!
    user_cart.add(product_sizes(:dress_56))

    user_cart.merge!(@cart)

    assert_equal 3, user_cart.reload.items_count
    assert_not Cart.exists?(@cart.id)
  end
end
