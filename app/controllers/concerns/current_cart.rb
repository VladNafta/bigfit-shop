# Кошик поточного відвідувача.
# Гість отримує кошик, id якого зберігається в сесії; після входу
# гостьовий кошик об'єднується з кошиком облікового запису.
module CurrentCart
  extend ActiveSupport::Concern

  included do
    helper_method :current_cart, :current_cart_count
  end

  private
    def current_cart
      @current_cart ||= if current_user
        current_user.cart || current_user.create_cart!
      else
        Cart.find_by(id: session[:cart_id], user_id: nil) || create_guest_cart
      end
    end

    def current_cart_count
      cart = current_user ? current_user.cart : Cart.find_by(id: session[:cart_id], user_id: nil)
      cart ? cart.items_count : 0
    end

    def create_guest_cart
      Cart.create!.tap { |cart| session[:cart_id] = cart.id }
    end

    # Викликається одразу після входу або реєстрації
    def merge_guest_cart(user)
      guest = Cart.find_by(id: session.delete(:cart_id), user_id: nil)
      return unless guest
      (user.cart || user.create_cart!).merge!(guest)
    end
end
