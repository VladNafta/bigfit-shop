# Спроба оплати замовлення банківською карткою
class Payment < ApplicationRecord
  belongs_to :order

  enum :status, { succeeded: 0, declined: 1 }

  validates :amount, numericality: { greater_than: 0 }
end
