# frozen_string_literal: true

module Fluence
  module Penelop
    module Models
      # Represents a provider/insurer reference
      class FournisseurConsomme < Base
        attribute :id_fournisseur, type: :string
        attribute :libelle_court, type: :string, inspect: true
        attribute :libelle_long, type: :string, inspect: true
        attribute :info_complementaire, type: :string
      end
    end
  end
end
