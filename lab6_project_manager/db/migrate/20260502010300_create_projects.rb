class CreateProjects < ActiveRecord::Migration[8.1]
  def change
    create_table :projects do |t|
      t.string :title, null: false
      t.string :category
      t.string :main_tag
      t.string :client, null: false
      t.text :description
      t.date :start_date
      t.date :deadline
      t.decimal :budget, precision: 12, scale: 2, null: false, default: 0
      t.integer :status, null: false, default: 0
      t.timestamps
    end
  end
end