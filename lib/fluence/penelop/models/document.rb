# frozen_string_literal: true

module Fluence
  module Penelop
    module Models
      # Represents a complete Penelop XML document.
      #
      # The Document is the root model containing all parsed data. It provides
      # convenient access to nested data through delegation and finder methods.
      #
      # @example Accessing data
      #   document.personnes              # => Array<Personne>
      #   document.contrats               # => Array<Contrat>
      #   document.find_contrat('CTR001') # => Contrat or nil
      #
      # @example Direct relation access (after setup_relations!)
      #   contrat = document.contrats.first
      #   contrat.produit                 # => Produit
      #   contrat.produit.fournisseur     # => FournisseurConsomme
      #
      class Document < Base
        # @return [Integer] Penelop format version (only v1 exists)
        VERSION = 1

        attribute :version_penelop, type: :integer, inspect: true
        attribute :build_penelop, type: :integer
        attribute :build_donnees_references, type: :integer
        attribute :date_creation, type: :time, inspect: true
        attribute :identifiant_interne_fichier, type: :string
        attribute :expediteur, type: :string, inspect: true
        attribute :flag_option_hierarchie_recursive, type: :string # OUI/NON

        # Relations
        has_one :donnee_reguliere, class_name: 'DonneeReguliere'
        has_one :donnee_specifique, class_name: 'DonneeSpecifique'

        # Delegations to donnee_reguliere
        delegate :destinataire, to: :donnee_reguliere
        delegate :personnes, :contrats, to: :destinataire, default: []
        delegate :find_personne, :find_contrat, to: :destinataire
        delegate :active_contrats, to: :destinataire, default: []
        delegate :total_valeur_acquise, to: :destinataire, default: 0

        # Delegations to donnee_specifique
        delegate :produits, to: :donnee_specifique, default: []
        delegate :find_produit,
                 :find_support_info,
                 :find_fournisseur,
                 :find_intermediaire,
                 :find_categorisation_support,
                 to: :donnee_specifique

        # Check if the document version is supported
        # @return [Boolean] true if version equals VERSION (1)
        def version_supported?
          version_penelop == VERSION
        end

        # Check if hierarchical recursion is enabled
        # @return [Boolean] true if flag_option_hierarchie_recursive is 'OUI'
        def hierarchie_recursive?
          flag_option_hierarchie_recursive == 'OUI'
        end

        # Get summary statistics for the document
        # @return [Hash] statistics including counts and totals
        def statistics
          {
            version: version_penelop,
            date_creation: date_creation,
            expediteur: expediteur,
            nombre_personnes: personnes.count,
            nombre_contrats: contrats.count,
            nombre_produits: produits.count,
            valeur_totale: total_valeur_acquise,
            contrats_actifs: active_contrats.count
          }
        end

        # Set document reference on all nested models for relation resolution.
        #
        # This method is called automatically by {Parser} after parsing.
        # Call it manually if you build a Document programmatically and want
        # to use `belongs_to` relations.
        #
        # @return [self] the document itself for chaining
        def setup_relations!
          assign_document_references(self)
          self
        end

        private

        # Recursively assign _document reference on all nested models
        def assign_document_references(model)
          return unless model.is_a?(Base)

          model._document = self

          model.class.associations.each do |name, config|
            value = model.send(name)
            if config[:type] == :has_many
              value.each { |item| assign_document_references(item) }
            elsif value
              assign_document_references(value)
            end
          end
        end
      end
    end
  end
end
