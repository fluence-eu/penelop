# frozen_string_literal: true

module Fluence
  module Penelop
    module Models
      # Represents an insurance or investment contract
      class Contrat < Base
        # Contract state codes
        STATES = {
          'ENC' => :active,      # En cours
          'TER' => :terminated,  # Terminé
          'RES' => :surrendered, # Racheté
          'ANN' => :cancelled    # Annulé
        }.freeze

        # Tax regime codes
        TAX_REGIMES = {
          'ASV' => :life_insurance,   # Assurance-vie
          'CAP' => :capitalization,   # Capitalisation
          'AUT' => :other             # Autre (PEA, compte-titres)
        }.freeze

        # Identifiers
        attribute :id_contrat, type: :string
        attribute :num_contrat, type: :string, inspect: true
        attribute :ancien_num_contrat, type: :string
        attribute :num_souscription, type: :string

        # References
        attribute :ref_id_produit, type: :string
        attribute :ref_id_conseiller, type: :string

        # Dates
        attribute :date_effet_contrat, type: :date
        attribute :date_effet_fiscale, type: :date
        attribute :date_situation, type: :date
        attribute :date_etat_contrat, type: :date
        attribute :date_terme, type: :date
        attribute :duree, type: :integer
        attribute :date_debut_historique_contrat, type: :date
        attribute :date_fin_historique_contrat, type: :date
        attribute :flag_resynchro_historique, type: :string

        # Characteristics
        attribute :code_regime_fiscal, type: :string
        attribute :code_option_fiscale, type: :string
        attribute :devise_de_reference, type: :string
        attribute :devise_de_communication, type: :string
        attribute :code_etat_contrat, type: :string, inspect: true
        attribute :code_mode_gestion, type: :string
        attribute :code_mandat_gestion, type: :string
        attribute :vp_periodicite, type: :string
        attribute :flag_multisupport, type: :string
        attribute :flag_demembrement, type: :string
        attribute :flag_nantissement, type: :string
        attribute :flag_beneficiaire_acceptant, type: :string

        # Address (contract-level)
        attribute :type_adresse, type: :string
        attribute :adr_ligne1, type: :string
        attribute :adr_ligne2, type: :string
        attribute :adr_ligne4, type: :string
        attribute :code_postal, type: :string
        attribute :ville, type: :string
        attribute :pays, type: :string

        # Banking
        attribute :iban, type: :string
        attribute :bic, type: :string
        attribute :titulaire, type: :string

        # Financial values
        attribute :valeur_acquise, type: :decimal, inspect: true
        attribute :valeur_acquise_date, type: :date
        attribute :valeur_rachat, type: :decimal
        attribute :valeur_rachat_date, type: :date
        attribute :montant_a_terme, type: :decimal
        attribute :somme_versements, type: :decimal
        attribute :somme_rachats, type: :decimal
        attribute :rpp_montant_unitaire, type: :decimal
        attribute :vp_montant_unitaire, type: :decimal

        # Advances (avances)
        attribute :avances_en_cours, type: :decimal
        attribute :dont_interets_sur_avance, type: :decimal
        attribute :somme_avances, type: :decimal
        attribute :somme_remboursement_avances, type: :decimal
        attribute :cumul_cession_annee_anterieure, type: :decimal

        # Metadata
        attribute :info_complementaire, type: :string

        # Relations
        has_many :roles, class_name: 'Role'
        has_many :support_composants, class_name: 'SupportComposant'
        has_many :evt_globaux, class_name: 'EvtGlobal'
        has_many :basket_links, class_name: 'BasketLink'

        belongs_to :produit, foreign_key: :ref_id_produit, finder: :find_produit
        belongs_to :conseiller, foreign_key: :ref_id_conseiller, finder: :find_intermediaire

        # Returns the symbolic state of the contract
        def state
          STATES[code_etat_contrat] || :unknown
        end

        # Returns the symbolic tax regime
        def tax_regime
          TAX_REGIMES[code_regime_fiscal] || :unknown
        end

        # Check if the contract is active
        def active?
          code_etat_contrat == 'ENC'
        end

        # Check if the contract is multisupport
        def multisupport?
          flag_multisupport == 'OUI'
        end

        # Check if the contract is pledged
        def pledged?
          flag_nantissement == 'OUI'
        end

        # Check if the contract has dismemberment
        def dismembered?
          flag_demembrement == 'OUI'
        end

        # Find the subscriber role
        def subscriber
          roles.find(&:subscriber?)
        end

        # Find the insured role
        def insured
          roles.find(&:insured?)
        end

        # Find all beneficiary roles
        def beneficiaries
          roles.select(&:beneficiary?)
        end

        # Calculate total gain/loss
        def gain_loss
          return nil unless valeur_acquise && somme_versements && somme_rachats

          valeur_acquise - somme_versements + somme_rachats
        end

        # Calculate performance percentage
        def performance_percentage
          return nil unless valeur_acquise && somme_versements&.positive?

          net_investment = somme_versements - (somme_rachats || 0)
          return nil if net_investment <= 0

          ((valeur_acquise - net_investment) / net_investment * 100).round(2)
        end

        # Get all validated events
        def validated_events
          evt_globaux.select(&:validated?)
        end

        # Calculate total fees from all events
        def total_fees
          evt_globaux.sum { |evt| evt.montant_total_frais || 0 }
        end
      end
    end
  end
end
