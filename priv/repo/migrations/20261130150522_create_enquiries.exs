defmodule Treesongs.Repo.Migrations.CreateEnquiries do
  use Ecto.Migration

  def change do
    create table(:enquiries) do
      add :plot_id, references(:plots, on_delete: :restrict), null: false
      add :name, :string, null: false
      add :email, :string, null: false
      add :phone, :string, null: false
      add :message, :text
      add :state, :string, null: false, default: "new"
      add :source, :string, null: false, default: "website"
      add :email_delivery_state, :string, null: false, default: "pending"

      timestamps(type: :utc_datetime)
    end

    create index(:enquiries, [:plot_id])
    create index(:enquiries, [:state, :inserted_at])

    create constraint(:enquiries, :state_allowed,
             check: "state IN ('new', 'contacted', 'qualified', 'closed', 'spam')"
           )

    create constraint(:enquiries, :email_delivery_state_allowed,
             check: "email_delivery_state IN ('pending', 'sent', 'failed')"
           )
  end
end
