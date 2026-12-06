class ChangeDealersNameToNull < ActiveRecord::Migration[8.0]
  def change
    change_column_null :dealers, :name, false
  end
end
