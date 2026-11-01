class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.references :delivery_method, null: false, foreign_key: true
      t.string :number, null: false
      t.integer :status, null: false, default: 0
      t.integer :payment_method, null: false, default: 0
      t.string :recipient_name, null: false
      t.string :phone, null: false
      t.string :city, null: false
      t.string :address, null: false # номер відділення або вулиця/будинок
      t.text :comment
      t.decimal :items_total, precision: 10, scale: 2, null: false, default: 0
      t.decimal :delivery_cost, precision: 10, scale: 2, null: false, default: 0
      t.decimal :total, precision: 10, scale: 2, null: false, default: 0
      t.datetime :paid_at
      t.timestamps
    end
    add_index :orders, :number, unique: true

    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.references :product_size, null: false, foreign_key: true
      t.string :product_name, null: false
      t.string :size, null: false
      t.decimal :price, precision: 10, scale: 2, null: false
      t.integer :quantity, null: false
      t.timestamps
    end
  end
end
