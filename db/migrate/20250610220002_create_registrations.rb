class CreateRegistrations < ActiveRecord::Migration[8.0]
  def change
    create_table :registrations do |t|
      t.references :event, null: false, foreign_key: true
      t.string :user_name, null: false
      t.datetime :registered_at, null: false
      t.string :status, null: false, default: "active"

      t.timestamps
    end

    add_index :registrations, [ :event_id, :user_name ],
              unique: true,
              where: "status = 'active'",
              name: "index_active_registrations_on_event_and_user"
    add_index :registrations, :status
  end
end
