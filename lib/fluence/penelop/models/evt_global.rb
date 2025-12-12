# frozen_string_literal: true

module Fluence
  module Penelop
    module Models
      # Represents a global event on a contract (payment, purchase, fees, etc.)
      class EvtGlobal < Base
        # Event type codes
        TYPES = {
          'ENT' => :entry_transfer,      # Entrée/Transfert
          'B_ACHAT' => :purchase,        # Achat
          'B_VENTE' => :sale,            # Vente
          'B_IN_ESPECE' => :cash_in,     # Opération espèces entrante
          'FRG' => :management_fees,     # Frais de gestion
          'DDR' => :dividend,            # Dividendes/Revenus
          'ARV' => :arbitrage,           # Arbitrage
          'OS1' => :special_operation    # Opération spéciale
        }.freeze

        # Status codes
        STATUSES = {
          'VAL' => :validated,
          'ANN' => :cancelled,
          'ATT' => :pending
        }.freeze

        # Identifiers
        attribute :id_evt_global, type: :string
        attribute :ref_expediteur_evt_global, type: :string
        attribute :code_expediteur_evt_global, type: :string
        attribute :id_evt_global_annule, type: :string

        # Type and status
        attribute :code_type_evt_global, type: :string, inspect: true
        attribute :code_soustype_evt_global, type: :string
        attribute :code_statut_evt, type: :string, inspect: true
        attribute :ordre, type: :integer

        # Dates
        attribute :date_reception_demande, type: :date
        attribute :date_derniere_modification, type: :time
        attribute :date_effet_evt, type: :date, inspect: true
        attribute :date_debut_ref_periode, type: :date
        attribute :date_fin_ref_periode, type: :date

        # Amounts
        attribute :montant_total_brut, type: :decimal, inspect: true
        attribute :montant_total_net, type: :decimal
        attribute :montant_total_frais, type: :decimal
        attribute :taux_frais_evt_global, type: :decimal
        attribute :montant_frais_lies_evt_detail, type: :decimal

        # Tax-related
        attribute :plus_value_taxable, type: :decimal
        attribute :prelvts_sociaux, type: :decimal
        attribute :prelvts_fiscaux, type: :decimal

        # Metadata
        attribute :commentaires, type: :string

        # Relations
        has_many :evt_details, class_name: 'EvtDetail'

        # Returns the symbolic type of the event
        def type
          TYPES[code_type_evt_global] || :unknown
        end

        # Returns the symbolic status of the event
        def status
          STATUSES[code_statut_evt] || :unknown
        end

        # Check if the event is validated
        def validated?
          code_statut_evt == 'VAL'
        end

        # Check if this is an arbitrage operation
        def arbitrage?
          code_type_evt_global == 'ARV'
        end

        # Check if this involves fees
        def has_fees? # rubocop:disable Naming/PredicatePrefix
          montant_total_frais&.positive?
        end
      end
    end
  end
end
