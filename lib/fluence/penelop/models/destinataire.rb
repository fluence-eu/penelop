# frozen_string_literal: true

module Fluence
  module Penelop
    module Models
      # Represents the recipient/intermediary of the data
      class Destinataire < Base
        attribute :ref_id_intermediaire, type: :string
        attribute :date_debut_historique, type: :date
        attribute :date_fin_historique, type: :date

        has_many :personnes, class_name: 'Personne'
        has_many :contrats, class_name: 'Contrat'

        # Find a person by ID
        def find_personne(id)
          personnes.find { |p| p.id_personne == id }
        end

        # Find a contract by ID
        def find_contrat(id)
          contrats.find { |c| c.id_contrat == id }
        end

        # Find a contract by number
        def find_contrat_by_number(num)
          contrats.find { |c| c.num_contrat == num }
        end

        # Get all active contracts
        def active_contrats
          contrats.select(&:active?)
        end

        # Calculate total portfolio value across all contracts
        def total_valeur_acquise
          contrats.sum { |c| c.valeur_acquise || 0 }
        end

        # Get all physical persons (not companies)
        def physical_persons
          personnes.reject(&:legal_entity?)
        end

        # Get all legal entities
        def legal_entities
          personnes.select(&:legal_entity?)
        end

        # Get the date range of the file
        def date_range
          return nil unless date_debut_historique && date_fin_historique

          date_debut_historique..date_fin_historique
        end
      end
    end
  end
end
