class CreateCategories < ActiveRecord::Migration[8.1]
  def change
    create_table :categories do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.integer :kind, null: false, default: 0 # 0 — одяг, 1 — взуття
      t.integer :position, null: false, default: 0
      t.string :image_name
      t.timestamps
    end
    add_index :categories, :slug, unique: true
  end
end
