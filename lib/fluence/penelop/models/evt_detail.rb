# frozen_string_literal: true

module Fluence
  module Penelop
    module Models
      # Represents the detail of an event on a specific support
      class EvtDetail < Base
        # Identifiers
        attribute :id_evt_detail, type: :string
        attribute :ref_id_interne_support_info_generale, type: :string
        attribute :isin_support_info_generale, type: :string, inspect: true

        # Valuation
        attribute :valeur_cotation_euro, type: :decimal
        attribute :valeur_cotation_dref, type: :decimal
        attribute :nombre_de_parts, type: :decimal, inspect: true
        attribute :montant_en_euro, type: :decimal, inspect: true
        attribute :montant_en_dref, type: :decimal
        attribute :montant_dans_la_devise, type: :decimal
        attribute :montant_frais_evt_detail_euro, type: :decimal
        attribute :montant_frais_evt_detail_dref, type: :decimal

        # Dates
        attribute :date_cotation, type: :date
        attribute :date_conversion, type: :time
        attribute :date_d_execution, type: :time

        # Currency
        attribute :code_devise_cotation, type: :string
        attribute :taux_conversion_devise, type: :decimal

        # Metadata
        attribute :info_complementaire, type: :string

        # Relations
        belongs_to :support_info,
                   foreign_key: :ref_id_interne_support_info_generale,
                   finder: :find_support_info

        # Check if this is a generated detail (e.g., cash counterpart in arbitrage)
        def generated?
          info_complementaire == 'generated'
        end
      end
    end
  end
end
