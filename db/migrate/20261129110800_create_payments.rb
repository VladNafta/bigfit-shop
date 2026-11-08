class CreatePayments < ActiveRecord::Migration[8.1]
  def change
    # Спроби оплати замовлення карткою через тестовий платіжний шлюз
    create_table :payments do |t|
      t.references :order, null: false, foreign_key: true
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.integer :status, null: false, default: 0
      t.string :card_brand
      t.string :card_last4
      t.string :transaction_id
      t.string :error_message
      t.timestamps
    end
    add_index :payments, :transaction_id, unique: true
  end
end
