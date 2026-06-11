class CreateEvents < ActiveRecord::Migration[8.0]
  def change
    create_table :events do |t|
      t.string :name, null: false
      t.integer :total_seats, null: false
      t.datetime :event_date, null: false

      t.timestamps
    end

    add_index :events, :name, unique: true
    add_index :events, :event_date
  end
end
