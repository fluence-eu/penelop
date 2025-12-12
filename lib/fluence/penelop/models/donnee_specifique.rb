# frozen_string_literal: true

module Fluence
  module Penelop
    module Models
      # Container for reference/master data
      class DonneeSpecifique < Base
        has_many :produits, class_name: 'Produit'
        has_many :fournisseurs_consommes, class_name: 'FournisseurConsomme'
        has_many :intermediaires_consommes, class_name: 'IntermediaireConsomme'
        has_many :supports_info_gen_consommes, class_name: 'SupportInfoGenConsomme'
        has_many :codes_categorisation_support, class_name: 'CodeCategorisationSupport'
        has_many :codes_evenement_expediteur, class_name: 'CodeEvenementExpediteur'

        # Find a product by ID
        def find_produit(id)
          produits.find { |p| p.id_produit == id }
        end

        # Find a supplier by ID
        def find_fournisseur(id)
          fournisseurs_consommes.find { |f| f.id_fournisseur == id }
        end

        # Find an intermediary by ID
        def find_intermediaire(id)
          intermediaires_consommes.find { |i| i.id_intermediaire == id }
        end

        # Find a support info by ID
        def find_support_info(id)
          supports_info_gen_consommes.find { |s| s.id_support_info_generale == id }
        end

        # Find a support info by ISIN code
        def find_support_by_isin(isin)
          supports_info_gen_consommes.find do |s|
            s.code_courant == isin && s.origine_du_code_courant == 'ISIN'
          end
        end

        # Get all cash/euro funds
        def cash_supports
          supports_info_gen_consommes.select(&:cash?)
        end

        # Find a categorization support by ID
        def find_categorisation_support(id)
          codes_categorisation_support.find { |c| c.id_categorisation_support == id }
        end

        # Find an event code by ID
        def find_code_evenement(id)
          codes_evenement_expediteur.find { |c| c.id_code_evenement_expediteur == id }
        end
      end
    end
  end
end
