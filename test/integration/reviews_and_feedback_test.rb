require "test_helper"

# Функції 4 і 5: відгуки користувачів та зворотний зв'язок
class ReviewsAndFeedbackTest < ActionDispatch::IntegrationTest
  test "гість бачить пропозицію увійти замість форми відгуку" do
    get product_path(products(:dress))
    assert_select "#reviews", /Увійдіть/
    assert_select "form#new_review", 0
  end

  test "покупець залишає відгук, повторний — заборонено" do
    sign_in_as users(:customer)
    params = { review: { rating: 5, fit: "true", body: "Чудова сукня, розмір відповідає." } }

    assert_difference "Review.count", 1 do
      post product_reviews_path(products(:dress)), params: params
    end
    follow_redirect!
    assert_select ".review", /Чудова сукня/
    assert_select ".rating-stars", minimum: 1

    assert_no_difference "Review.count" do
      post product_reviews_path(products(:dress)), params: params
    end
  end

  test "відгук без оцінки не зберігається" do
    sign_in_as users(:customer)
    assert_no_difference "Review.count" do
      post product_reviews_path(products(:dress)), params: { review: { body: "Без оцінки, але довгий текст" } }
    end
  end

  test "гість надсилає звернення через форму зворотного зв'язку" do
    get new_contact_message_path
    assert_response :success

    assert_difference "ContactMessage.count", 1 do
      post contact_messages_path, params: { contact_message: { name: "Марія", email: "maria@example.com",
                                                               topic: "Підбір розміру", body: "Який розмір пальта при обхваті 126?" } }
    end
    follow_redirect!
    assert_select ".alert-success", /Звернення отримано/
    assert ContactMessage.last.fresh?
  end

  test "звернення з некоректним email не приймається" do
    post contact_messages_path, params: { contact_message: { name: "Марія", email: "не-email", topic: "Інше", body: "Текст повідомлення" } }
    assert_response :unprocessable_entity
  end

  test "адміністратор відповідає на звернення, покупець бачить відповідь" do
    message = ContactMessage.create!(user: users(:customer), name: "Олена", email: "olena@example.com",
                                     topic: "Обмін і повернення", body: "Чи можна обміняти розмір?")
    sign_in_as users(:admin)
    patch admin_contact_message_path(message), params: { contact_message: { reply: "Так, протягом 30 днів." } }
    assert message.reload.answered?

    sign_out
    sign_in_as users(:customer)
    get new_contact_message_path
    assert_select ".review", /Так, протягом 30 днів/
  end
end
