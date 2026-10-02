class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.references :category, null: false, foreign_key: true
      t.string :name, null: false
      t.string :slug, null: false
      t.string :brand
      t.text :description
      t.decimal :price, precision: 10, scale: 2, null: false
      t.decimal :old_price, precision: 10, scale: 2
      t.integer :gender, null: false, default: 0 # жінкам / чоловікам / унісекс
      t.string :color
      t.string :material
      t.string :image_name # ілюстрація з app/assets/images/products
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :products, :slug, unique: true
    add_index :products, [ :active, :gender ]
  end
end
