require "test_helper"

class PaymentGatewayTest < ActiveSupport::TestCase
  setup do
    user = users(:customer)
    cart = user.create_cart!
    cart.add(product_sizes(:sneaker_46))
    @order = Order.place_from_cart(cart, user: user, attributes: {
      recipient_name: "Олена", phone: "+380671112233", city: "Київ", address: "Відділення №1",
      delivery_method_id: delivery_methods(:np_branch).id, payment_method: "card"
    })
    @valid = { number: "4242 4242 4242 4242", expiry: "12/30", cvv: "123", holder: "OLENA KOVAL" }
  end

  test "алгоритм Луна" do
    assert PaymentGateway.luhn_valid?("4242424242424242")
    assert_not PaymentGateway.luhn_valid?("4242424242424241")
  end

  test "успішна оплата позначає замовлення оплаченим" do
    result = PaymentGateway.charge(order: @order, **@valid)

    assert result.success?
    assert_equal "Visa", result.brand
    assert_equal "4242", result.last4
    assert @order.reload.paid?
    assert_not_nil @order.paid_at
    assert_equal @order.total, @order.payments.first.amount
  end

  test "відмова банку не змінює статус замовлення" do
    result = PaymentGateway.charge(order: @order, **@valid.merge(number: "4000 0000 0000 0002"))

    assert_not result.success?
    assert_equal "Недостатньо коштів на картці", result.error
    assert @order.reload.pending_payment?
    assert @order.payments.first.declined?
  end

  test "прострочена картка відхиляється" do
    result = PaymentGateway.charge(order: @order, **@valid.merge(expiry: "01/20"))
    assert_equal "Строк дії картки минув", result.error
  end

  test "неправильний номер картки відхиляється" do
    result = PaymentGateway.charge(order: @order, **@valid.merge(number: "1234 5678 9012 3456"))
    assert_equal "Неправильний номер картки", result.error
  end

  test "повний номер картки не зберігається" do
    PaymentGateway.charge(order: @order, **@valid)
    payment = @order.payments.first
    assert_equal "4242", payment.card_last4
    assert_not payment.attributes.values.any? { |v| v.to_s.include?("4242424242424242") }
  end
end
