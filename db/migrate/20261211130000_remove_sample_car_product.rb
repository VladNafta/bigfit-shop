# Прибирає тестовий автомобіль, який потрапив у базу з seed-даних
class RemoveSampleCarProduct < ActiveRecord::Migration[8.1]
  def up
    Product.where(image_name: "car-suv-graphite.svg").destroy_all
  end

  def down; end
end
