# frozen_string_literal: true

module Fluence
  module Penelop
    module Models
      # Represents a position/holding in an investment support
      class SupportComposant < Base
        # Identifiers
        attribute :id_support_composant, type: :string
        attribute :ref_id_support_info_generale, type: :string
        attribute :isin_support_info_generale, type: :string, inspect: true
        attribute :ref_id_regroupement, type: :string

        # Management
        attribute :flag_mandat_gestion, type: :string

        # Valuation
        attribute :valeur_cotation_euro, type: :decimal
        attribute :nombre_de_parts, type: :decimal, inspect: true
        attribute :montant_en_euro, type: :decimal, inspect: true
        attribute :montant_dans_la_devise, type: :decimal
        attribute :montant_dans_la_dref, type: :decimal

        # Dates
        attribute :date_cotation, type: :date
        attribute :date_valorisation, type: :date
        attribute :date_conversion, type: :date

        # Currency
        attribute :code_devise_cotation, type: :string
        attribute :taux_conversion_devise, type: :decimal
        attribute :taux_conversion_dref_devise, type: :decimal

        # Bond-specific (coupon)
        attribute :coupon_couru, type: :decimal
        attribute :flag_coupon_couru_inclus, type: :string # OUI/NON

        # Indicators
        attribute :indicateur_de_pmv, type: :decimal # Plus/moins-value
        attribute :code_ref_calcul_indicateur, type: :string
        attribute :flag_quantite_exprimee_en_montant, type: :string # OUI/NON

        # Metadata
        attribute :info_complementaire, type: :string

        # Relations
        belongs_to :support_info,
                   foreign_key: :ref_id_support_info_generale,
                   finder: :find_support_info

        # Check if quantity is expressed as amount (not units)
        def quantity_as_amount?
          flag_quantite_exprimee_en_montant == 'OUI'
        end

        # Check if there is a currency conversion
        def converted?
          code_devise_cotation && code_devise_cotation != 'EUR' && taux_conversion_devise
        end

        # Calculate the gain/loss percentage if PMV indicator is available
        def gain_loss_percentage
          return nil if !indicateur_de_pmv || !valeur_cotation_euro&.positive?

          ((indicateur_de_pmv - valeur_cotation_euro) / valeur_cotation_euro * 100).round(2)
        end

        # Check if this is a cash position (typically ID 999999999)
        def cash?
          ref_id_support_info_generale == '999999999' ||
            id_support_composant == '999999999'
        end
      end
    end
  end
end
