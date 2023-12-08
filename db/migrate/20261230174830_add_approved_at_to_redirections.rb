class AddApprovedAtToRedirections < ActiveRecord::Migration[8.1]
  def up
    add_column :redirections, :approved_at, :timestamp, null: true

    # Existing redirections are already approved
    ActiveRecord::Base.connection.execute <<-SQL
        UPDATE redirections
        SET approved_at = NOW()
    SQL
  end

  def down
    remove_column :redirections, :approved_at
  end
end
