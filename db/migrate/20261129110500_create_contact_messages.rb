class CreateContactMessages < ActiveRecord::Migration[8.1]
  def change
    # Звернення через форму зворотного зв'язку
    create_table :contact_messages do |t|
      t.references :user, foreign_key: true
      t.string :name, null: false
      t.string :email, null: false
      t.string :phone
      t.string :topic, null: false
      t.text :body, null: false
      t.integer :status, null: false, default: 0
      t.text :reply
      t.datetime :replied_at
      t.timestamps
    end
  end
end
