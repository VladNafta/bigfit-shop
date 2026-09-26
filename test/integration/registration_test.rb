require "test_helper"

# Функція 1: реєстрація
class RegistrationTest < ActionDispatch::IntegrationTest
  test "новий покупець реєструється і одразу входить" do
    get new_registration_path
    assert_response :success

    assert_difference "User.count", 1 do
      post registration_path, params: { user: { name: "Марія Іваненко", email_address: "maria@example.com",
                                                phone: "+380991234567", password: "secret123", password_confirmation: "secret123" } }
    end
    assert_redirected_to root_path
    follow_redirect!
    assert_select ".alert-success", /Вітаємо, Марія Іваненко/
    assert_select ".dropdown-toggle", "Марія"
    assert User.find_by(email_address: "maria@example.com").customer?
  end

  test "реєстрація з помилками показує повідомлення" do
    assert_no_difference "User.count" do
      post registration_path, params: { user: { name: "", email_address: users(:customer).email_address,
                                                password: "123", password_confirmation: "456" } }
    end
    assert_response :unprocessable_entity
    assert_select ".alert-danger li", minimum: 3
  end

  test "покупець не може змінити собі роль через форму" do
    post registration_path, params: { user: { name: "Хакер", email_address: "h@example.com", password: "secret123",
                                              password_confirmation: "secret123", role: "admin" } }
    assert User.find_by(email_address: "h@example.com").customer?
  end
end
