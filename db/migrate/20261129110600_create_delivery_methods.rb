class CreateDeliveryMethods < ActiveRecord::Migration[8.1]
  def change
    create_table :delivery_methods do |t|
      t.string :name, null: false
      t.string :code, null: false
      t.string :description
      t.decimal :price, precision: 10, scale: 2, null: false, default: 0
      t.decimal :free_from, precision: 10, scale: 2 # безкоштовно від цієї суми
      t.integer :address_type, null: false, default: 0 # відділення / адреса / самовивіз
      t.string :estimate # орієнтовний термін
      t.boolean :active, null: false, default: true
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :delivery_methods, :code, unique: true
  end
end
