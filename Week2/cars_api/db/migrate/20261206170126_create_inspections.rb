class CreateInspections < ActiveRecord::Migration[8.0]
  def change
    create_table :inspections do |t|
      t.references :car, null: false, foreign_key: true
      t.string :status
      t.text :notes

      t.timestamps
    end
  end
end
