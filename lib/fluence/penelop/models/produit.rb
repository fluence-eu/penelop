# frozen_string_literal: true

module Fluence
  module Penelop
    module Models
      # Represents a financial product (assurance-vie, PEA, etc.)
      class Produit < Base
        attribute :id_produit, type: :string
        attribute :ref_id_fournisseur, type: :string
        attribute :designation, type: :string, inspect: true
        attribute :code_type_produit, type: :string, inspect: true # AVE, CAP, CTI, PEA
        attribute :code_regime_fiscal, type: :string # ASV, CAP, AUT
        attribute :code_interne_produit, type: :string
        attribute :flag_multisupport, type: :string  # OUI/NON

        # Relations
        belongs_to :fournisseur, foreign_key: :ref_id_fournisseur, finder: :find_fournisseur

        def multisupport?
          flag_multisupport == 'OUI'
        end
      end
    end
  end
end
