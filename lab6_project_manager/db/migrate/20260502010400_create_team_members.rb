class CreateTeamMembers < ActiveRecord::Migration[8.1]
  def change
    create_table :team_members do |t|
      t.string :name, null: false
      t.string :role, null: false
      t.references :project, null: false, foreign_key: true
      t.timestamps
    end
  end
end