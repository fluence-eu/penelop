# frozen_string_literal: true

require 'nokogiri'

module Fluence
  module Penelop
    # Parses Penelop XML files into Document model objects.
    #
    # The parser converts XML elements and attributes to Ruby model instances
    # using the mappings defined in {Schema}. All attribute values are automatically
    # coerced to their appropriate types (String, Integer, BigDecimal, Date, Time).
    #
    # After parsing, the document's relations are automatically set up via
    # {Document#setup_relations!}, enabling direct access to related objects
    # through the `belongs_to` associations.
    #
    # @example Parsing an XML string
    #   parser = Fluence::Penelop::Parser.new
    #   document = parser.parse(xml_string)
    #   document.contrats.first.produit  # => <Produit>
    #
    # @example Parsing a file
    #   document = parser.parse_file('/path/to/file.xml')
    #
    # @example Strict mode (raises on malformed XML)
    #   parser = Fluence::Penelop::Parser.new(strict: true)
    #
    # @see Schema for XML attribute mappings
    # @see Document for the parsed document structure
    class Parser
      # Inverted schema mappings for parsing (XML -> Ruby)
      DOCUMENT_ATTRS = Schema.invert(Schema::DOCUMENT)
      DESTINATAIRE_ATTRS = Schema.invert(Schema::DESTINATAIRE)
      PERSONNE_ATTRS = Schema.invert(Schema::PERSONNE)
      CONTRAT_ATTRS = Schema.invert(Schema::CONTRAT)
      ROLE_ATTRS = Schema.invert(Schema::ROLE)
      SUPPORT_COMPOSANT_ATTRS = Schema.invert(Schema::SUPPORT_COMPOSANT)
      EVT_GLOBAL_ATTRS = Schema.invert(Schema::EVT_GLOBAL)
      EVT_DETAIL_ATTRS = Schema.invert(Schema::EVT_DETAIL)
      PRODUIT_ATTRS = Schema.invert(Schema::PRODUIT)
      FOURNISSEUR_ATTRS = Schema.invert(Schema::FOURNISSEUR)
      INTERMEDIAIRE_ATTRS = Schema.invert(Schema::INTERMEDIAIRE)
      SUPPORT_INFO_ATTRS = Schema.invert(Schema::SUPPORT_INFO)
      BASKET_LINK_ATTRS = Schema.invert(Schema::BASKET_LINK)
      CODE_CATEGORISATION_ATTRS = Schema.invert(Schema::CODE_CATEGORISATION)
      CODE_EVENEMENT_ATTRS = Schema.invert(Schema::CODE_EVENEMENT)

      # Initialize a new parser
      # @param options [Hash] parser options
      # @option options [Boolean] :strict (false) raise on malformed XML
      def initialize(options = {})
        @strict = options.fetch(:strict, false)
      end

      # Parse an XML string into a Document
      # @param xml_string [String] XML content
      # @return [Document] Parsed document
      def parse(xml_string)
        doc = Nokogiri::XML(xml_string) do |config|
          config.strict if @strict
        end

        raise InvalidFormatError, 'Empty or invalid XML' if doc.root.nil?

        unless doc.root.name == 'penelop'
          raise InvalidFormatError,
                "Expected 'penelop' root element, got '#{doc.root.name}'"
        end

        parse_penelop(doc.root)
      end

      # Parse an XML file into a Document
      # @param path [String] Path to XML file
      # @return [Document] Parsed document
      def parse_file(path)
        raise FileNotFoundError, path unless File.exist?(path)

        content = File.read(path)
        parse(content)
      rescue Errno::EACCES
        raise PermissionError.new(path, operation: :read)
      end

      # Parse from an IO object
      # @param io [IO] IO object
      # @return [Document] Parsed document
      def parse_io(io)
        content = io.read
        parse(content)
      end

      private

      def parse_penelop(node)
        attrs = extract_attributes(node, DOCUMENT_ATTRS)
        document = Models::Document.new(**attrs)

        donnee_reg_node = node.at_xpath('donnee_reguliere')
        document.donnee_reguliere = parse_donnee_reguliere(donnee_reg_node) if donnee_reg_node

        donnee_spec_node = node.at_xpath('donnee_specifique')
        document.donnee_specifique = parse_donnee_specifique(donnee_spec_node) if donnee_spec_node

        # Set document reference on all nested models for relation resolution
        document.setup_relations!

        document
      end

      def parse_donnee_reguliere(node)
        donnee_reguliere = Models::DonneeReguliere.new

        dest_node = node.at_xpath('destinataire')
        donnee_reguliere.destinataire = parse_destinataire(dest_node) if dest_node

        donnee_reguliere
      end

      def parse_destinataire(node)
        attrs = extract_attributes(node, DESTINATAIRE_ATTRS)
        destinataire = Models::Destinataire.new(**attrs)

        # Parse personnes
        destinataire.personnes = node.xpath('personnes/personne').map do |personne_node|
          parse_personne(personne_node)
        end

        # Parse contrats
        destinataire.contrats = node.xpath('contrats/contrat').map do |contrat_node|
          parse_contrat(contrat_node)
        end

        destinataire
      end

      def parse_personne(node)
        attrs = extract_attributes(node, PERSONNE_ATTRS)
        Models::Personne.new(**attrs)
      end

      def parse_contrat(node)
        attrs = extract_attributes(node, CONTRAT_ATTRS)
        contrat = Models::Contrat.new(**attrs)

        # Parse roles
        contrat.roles = node.xpath('roles/role').map do |role_node|
          parse_role(role_node)
        end

        # Parse support_composants
        contrat.support_composants = node.xpath('support_composants/support_composant')
                                         .map { |n| parse_support_composant(n) }

        # Parse evt_globaux
        contrat.evt_globaux = node.xpath('evt_globaux/evt_global').map do |evt_node|
          parse_evt_global(evt_node)
        end

        # Parse basket_links
        contrat.basket_links = node.xpath('basket_links/basket_link').map do |link_node|
          parse_basket_link(link_node)
        end

        contrat
      end

      def parse_role(node)
        attrs = extract_attributes(node, ROLE_ATTRS)
        Models::Role.new(**attrs)
      end

      def parse_support_composant(node)
        attrs = extract_attributes(node, SUPPORT_COMPOSANT_ATTRS)
        Models::SupportComposant.new(**attrs)
      end

      def parse_evt_global(node)
        attrs = extract_attributes(node, EVT_GLOBAL_ATTRS)
        evt_global = Models::EvtGlobal.new(**attrs)

        evt_global.evt_details = node.xpath('evt_details/evt_detail').map do |detail_node|
          parse_evt_detail(detail_node)
        end

        evt_global
      end

      def parse_evt_detail(node)
        attrs = extract_attributes(node, EVT_DETAIL_ATTRS)
        Models::EvtDetail.new(**attrs)
      end

      def parse_donnee_specifique(node)
        donnee_specifique = Models::DonneeSpecifique.new

        donnee_specifique.produits = node.xpath('produit').map do |produit_node|
          parse_produit(produit_node)
        end

        donnee_specifique.fournisseurs_consommes = node.xpath('fournisseur_consomme')
                                                       .map { |n| parse_fournisseur(n) }

        donnee_specifique.intermediaires_consommes = node.xpath('intermediaire_consomme')
                                                         .map { |n| parse_intermediaire(n) }

        donnee_specifique.supports_info_gen_consommes = node.xpath('support_info_gen_consomme')
                                                            .map { |n| parse_support_info(n) }

        donnee_specifique.codes_categorisation_support = node.xpath('code_categorisation_support')
                                                             .map { |n| parse_code_categorisation(n) }

        donnee_specifique.codes_evenement_expediteur = node.xpath('code_evenement_expediteur')
                                                           .map { |n| parse_code_evenement(n) }

        donnee_specifique
      end

      def parse_produit(node)
        attrs = extract_attributes(node, PRODUIT_ATTRS)
        Models::Produit.new(**attrs)
      end

      def parse_fournisseur(node)
        attrs = extract_attributes(node, FOURNISSEUR_ATTRS)
        Models::FournisseurConsomme.new(**attrs)
      end

      def parse_intermediaire(node)
        attrs = extract_attributes(node, INTERMEDIAIRE_ATTRS)
        Models::IntermediaireConsomme.new(**attrs)
      end

      def parse_support_info(node)
        attrs = extract_attributes(node, SUPPORT_INFO_ATTRS)
        Models::SupportInfoGenConsomme.new(**attrs)
      end

      def parse_basket_link(node)
        attrs = extract_attributes(node, BASKET_LINK_ATTRS)
        Models::BasketLink.new(**attrs)
      end

      def parse_code_categorisation(node)
        attrs = extract_attributes(node, CODE_CATEGORISATION_ATTRS)
        Models::CodeCategorisationSupport.new(**attrs)
      end

      def parse_code_evenement(node)
        attrs = extract_attributes(node, CODE_EVENEMENT_ATTRS)
        Models::CodeEvenementExpediteur.new(**attrs)
      end

      # Extract attributes from XML node using mapping
      def extract_attributes(node, mapping)
        mapping.each_with_object({}) do |(xml_attr, ruby_attr), attrs|
          value = node[xml_attr]
          attrs[ruby_attr] = value if value
        end
      end
    end
  end
end
