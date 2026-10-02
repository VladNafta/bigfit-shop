class CreateProductSizes < ActiveRecord::Migration[8.1]
  def change
    # Розмірна сітка товару із залишками на складі
    create_table :product_sizes do |t|
      t.references :product, null: false, foreign_key: true
      t.string :size, null: false
      t.integer :stock, null: false, default: 0
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :product_sizes, [ :product_id, :size ], unique: true
  end
end
