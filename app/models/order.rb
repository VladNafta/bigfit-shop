# Замовлення покупця
class Order < ApplicationRecord
  belongs_to :user
  belongs_to :delivery_method
  has_many :order_items, dependent: :destroy
  has_many :payments, -> { order(created_at: :desc) }, dependent: :destroy

  enum :status, { pending_payment: 0, paid: 1, processing: 2, shipped: 3, delivered: 4, cancelled: 5 }
  enum :payment_method, { card: 0, cash_on_delivery: 1 }

  STATUS_NAMES = {
    "pending_payment" => "Очікує оплати", "paid" => "Оплачено", "processing" => "Комплектується",
    "shipped" => "Відправлено", "delivered" => "Доставлено", "cancelled" => "Скасовано"
  }.freeze
  PAYMENT_NAMES = { "card" => "Онлайн карткою", "cash_on_delivery" => "Накладений платіж" }.freeze

  validates :recipient_name, :city, :address, presence: true
  validates :phone, presence: true, format: { with: /\A\+?380\d{9}\z/, message: "має бути у форматі +380XXXXXXXXX" }
  validates :number, presence: true, uniqueness: true

  normalizes :phone, with: ->(p) { p.gsub(/[^\d+]/, "") }

  before_validation :assign_number, on: :create

  scope :recent, -> { order(created_at: :desc) }

  def status_name = STATUS_NAMES[status]
  def payment_name = PAYMENT_NAMES[payment_method]

  # Створює замовлення з кошика: копіює позиції, списує залишки, рахує суми.
  # Повертає замовлення; якщо щось не так — замовлення з помилками і без збереження.
  def self.place_from_cart(cart, user:, attributes:)
    order = user.orders.new(attributes)
    order.errors.add(:base, "Кошик порожній") and return order if cart.empty?
    return order unless order.valid?

    transaction do
      cart.cart_items.includes(product_size: :product).each do |item|
        size = item.product_size.lock!
        if item.quantity > size.stock
          order.errors.add(:base, "#{size.product.name} (розмір #{size.size}): на складі лише #{size.stock} шт.")
          raise ActiveRecord::Rollback
        end
        size.update!(stock: size.stock - item.quantity)
        order.order_items.build(product_size: size, product_name: size.product.name,
                                size: size.size, price: size.product.price, quantity: item.quantity)
      end

      order.items_total = order.order_items.sum { |i| i.price * i.quantity }
      order.delivery_cost = order.delivery_method.cost_for(order.items_total)
      order.total = order.items_total + order.delivery_cost
      order.status = order.cash_on_delivery? ? :processing : :pending_payment
      order.save!
      cart.cart_items.destroy_all
    end
    order
  end

  def mark_paid!
    update!(status: :paid, paid_at: Time.current)
  end

  def payable? = card? && pending_payment?

  private
    def assign_number
      self.number ||= "BF-#{Time.current.strftime('%y%m%d')}-#{SecureRandom.random_number(10_000).to_s.rjust(4, '0')}"
    end
end
