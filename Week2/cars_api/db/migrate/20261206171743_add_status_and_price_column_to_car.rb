class AddStatusAndPriceColumnToCar < ActiveRecord::Migration[8.0]
  def change
    add_column :cars, :price, :integer
    add_column :cars, :status, :string
  end
end
