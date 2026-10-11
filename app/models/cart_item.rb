# Позиція в кошику
class CartItem < ApplicationRecord
  belongs_to :cart, touch: true
  belongs_to :product_size

  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validate :quantity_in_stock

  delegate :product, to: :product_size

  def subtotal = product.price * quantity

  private
    def quantity_in_stock
      return if product_size.nil? || quantity.to_i <= product_size.stock
      errors.add(:quantity, "перевищує наявність на складі (#{product_size.stock} шт.)")
    end
end
