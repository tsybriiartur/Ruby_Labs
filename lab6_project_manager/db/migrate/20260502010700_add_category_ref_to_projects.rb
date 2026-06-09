class AddCategoryRefToProjects < ActiveRecord::Migration[8.1]
  def change
    remove_column :projects, :category, :string if column_exists?(:projects, :category)

    unless column_exists?(:projects, :category_id)
      add_reference :projects, :category, foreign_key: true
    end
  end
end