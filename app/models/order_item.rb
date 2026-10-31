# Позиція замовлення (ціна і назва фіксуються на момент покупки)
class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product_size

  def subtotal = price * quantity
  def product = product_size.product
end
