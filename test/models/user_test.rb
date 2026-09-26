require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "email нормалізується до нижнього регістру без пробілів" do
    user = User.new(email_address: "  NEW@Example.COM ")
    assert_equal "new@example.com", user.email_address
  end

  test "новий користувач за замовчуванням — покупець" do
    user = User.create!(name: "Іван", email_address: "ivan@example.com", password: "password123")
    assert user.customer?
    assert_not user.admin?
  end

  test "email має бути унікальним" do
    user = User.new(name: "Дубль", email_address: users(:customer).email_address, password: "password123")
    assert_not user.valid?
    assert user.errors.of_kind?(:email_address, :taken)
  end

  test "пароль коротший за 8 символів не приймається" do
    user = User.new(name: "Іван", email_address: "short@example.com", password: "1234567")
    assert_not user.valid?
    assert user.errors.of_kind?(:password, :too_short)
  end

  test "телефон перевіряється за українським форматом" do
    user = users(:customer)
    user.phone = "+38 (067) 111-22-33"
    assert user.valid?, "пробіли й дужки мають видалятися"
    assert_equal "+380671112233", user.phone
    user.phone = "12345"
    assert_not user.valid?
  end
end
