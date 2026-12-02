# frozen_string_literal: true

module Fluence
  module Penelop
    module Models
      # Represents general information about an investment support (fund, stock, etc.)
      class SupportInfoGenConsomme < Base
        attribute :id_support_info_generale, type: :string
        attribute :ref_id_fournisseur, type: :string
        attribute :ref_id_categorisation_support, type: :string # UCP, ENG, VRT

        # Code identifiers
        attribute :origine_du_code_courant, type: :string # ISIN, FONG, AUTR, ESPE
        attribute :code_courant, type: :string, inspect: true
        attribute :origine_du_code_precedent, type: :string
        attribute :code_precedent, type: :string

        # Description
        attribute :designation, type: :string, inspect: true
        attribute :societe_de_gestion, type: :string

        # Currency
        attribute :code_devise_cotation, type: :string # EUR, USD, etc.
        attribute :flag_mode_de_cotation, type: :string # OUI/NON

        # Bond-specific
        attribute :nominal, type: :decimal

        # Commercialization
        attribute :date_fin_de_commercialisation, type: :date

        # Returns the ISIN code if available
        def isin
          code_courant if origine_du_code_courant == 'ISIN'
        end

        # Relations
        belongs_to :fournisseur, foreign_key: :ref_id_fournisseur, finder: :find_fournisseur
        belongs_to :categorisation,
                   foreign_key: :ref_id_categorisation_support,
                   finder: :find_categorisation_support

        # Check if this is a cash/euro fund
        def cash?
          origine_du_code_courant == 'ESPE' || ref_id_categorisation_support == 'ENG'
        end
      end
    end
  end
end
