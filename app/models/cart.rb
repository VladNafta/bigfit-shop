# Кошик покупця (гостьовий — за сесією, або прив'язаний до користувача)
class Cart < ApplicationRecord
  belongs_to :user, optional: true
  has_many :cart_items, -> { order(:created_at) }, dependent: :destroy
  has_many :product_sizes, through: :cart_items

  # Додає розмір товару в кошик або збільшує кількість
  def add(product_size, quantity = 1)
    item = cart_items.find_or_initialize_by(product_size: product_size)
    item.quantity = (item.new_record? ? 0 : item.quantity) + quantity.to_i
    item.save
    item
  end

  # Переносить товари з гостьового кошика після входу
  def merge!(other)
    return if other.nil? || other == self
    other.cart_items.each do |item|
      merged = add(item.product_size, item.quantity)
      # якщо разом більше, ніж на складі — беремо максимум доступного
      merged.update(quantity: item.product_size.stock) if merged.errors.any? && item.product_size.stock.positive?
    end
    other.destroy
  end

  def items_count = cart_items.sum(:quantity)

  def total = cart_items.includes(product_size: :product).sum(&:subtotal)

  def empty? = cart_items.none?
end
