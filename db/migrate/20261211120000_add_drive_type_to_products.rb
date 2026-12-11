# Тип ходу для автомобілів: на колесах або на гусениці (для одягу і взуття не заповнюється)
class AddDriveTypeToProducts < ActiveRecord::Migration[8.1]
  def change
    add_column :products, :drive_type, :integer
  end
end
