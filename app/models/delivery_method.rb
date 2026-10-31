# Спосіб доставки та його вартість
class DeliveryMethod < ApplicationRecord
  has_many :orders, dependent: :restrict_with_error

  # branch — відділення/поштомат, courier — адреса, pickup — магазин
  enum :address_type, { branch: 0, courier: 1, pickup: 2 }

  validates :name, :code, presence: true
  validates :code, uniqueness: true
  validates :price, numericality: { greater_than_or_equal_to: 0 }

  scope :available, -> { where(active: true).order(:position) }

  # Вартість доставки для суми замовлення (з урахуванням безкоштовної)
  def cost_for(amount)
    return 0 if free_from.present? && amount >= free_from
    price
  end

  def address_label
    case address_type
    when "branch" then "Номер відділення або поштомату"
    when "courier" then "Вулиця, будинок, квартира"
    else "Адреса магазину"
    end
  end
end
