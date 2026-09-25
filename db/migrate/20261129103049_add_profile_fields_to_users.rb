class AddProfileFieldsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :name, :string, null: false, default: ""
    add_column :users, :phone, :string
    # 0 — покупець, 1 — адміністратор
    add_column :users, :role, :integer, null: false, default: 0
  end
end
