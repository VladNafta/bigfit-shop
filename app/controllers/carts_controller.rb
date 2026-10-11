# Перегляд кошика
class CartsController < ApplicationController
  allow_unauthenticated_access

  def show
    @cart = current_cart
    @items = @cart.cart_items.includes(product_size: :product)
  end
end
