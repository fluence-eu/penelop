# frozen_string_literal: true

module Fluence
  module Penelop
    module Models
      # Represents an intermediary reference
      class IntermediaireConsomme < Base
        attribute :id_intermediaire, type: :string
        attribute :code_interne1, type: :string
        attribute :code_interne1_precedent, type: :string
        attribute :code_interne2, type: :string
        attribute :code_interne3, type: :string
        attribute :denomination, type: :string, inspect: true
        attribute :nom, type: :string, inspect: true
        attribute :code_civilite, type: :string
        attribute :siren, type: :string
        attribute :orias, type: :string
        attribute :date_creation, type: :time
      end
    end
  end
end
