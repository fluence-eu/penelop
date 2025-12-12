# frozen_string_literal: true

require 'nokogiri'

module Fluence
  module Penelop
    # Serializes Document model objects to Penelop XML format.
    #
    # The serializer converts Ruby model instances back to XML elements and
    # attributes using the mappings defined in {Schema}. Values are automatically
    # formatted for XML output (dates, decimals, booleans).
    #
    # @example Basic serialization
    #   serializer = Fluence::Penelop::Serializer.new
    #   xml_string = serializer.serialize(document)
    #
    # @example Writing to file
    #   serializer.serialize_to_file(document, '/path/to/output.xml')
    #
    # @example Compact output (no indentation)
    #   serializer = Fluence::Penelop::Serializer.new(pretty: false)
    #
    # @see Schema for XML attribute mappings
    # @see Parser for parsing XML back to models
    class Serializer
      # Initialize a new serializer
      # @param options [Hash] serializer options
      # @option options [String] :encoding ('UTF-8') XML encoding
      # @option options [Integer] :indent (2) indentation spaces
      # @option options [Boolean] :pretty (true) pretty print output
      def initialize(options = {})
        @encoding = options.fetch(:encoding, 'UTF-8')
        @indent = options.fetch(:indent, 2)
        @pretty = options.fetch(:pretty, true)
      end

      # Serialize a Document to XML string
      # @param document [Document] The document to serialize
      # @return [String] XML string
      def serialize(document)
        raise ArgumentError, 'Document cannot be nil' unless document

        builder = Nokogiri::XML::Builder.new(encoding: @encoding) do |xml|
          build_penelop(xml, document)
        end

        format_output(builder)
      end

      # Serialize a Document and write to file
      # @param document [Document] The document to serialize
      # @param path [String] File path to write to
      def serialize_to_file(document, path)
        xml_string = serialize(document)
        File.write(path, xml_string)
      end

      private

      def format_output(builder)
        if @pretty
          builder.to_xml(indent: @indent)
        else
          builder.to_xml(save_with: Nokogiri::XML::Node::SaveOptions::AS_XML)
        end
      end

      def build_penelop(xml, document)
        attrs = build_attributes(document, Schema::DOCUMENT)
        xml.penelop(attrs) do
          build_donnee_reguliere(xml, document.donnee_reguliere) if document.donnee_reguliere
          build_donnee_specifique(xml, document.donnee_specifique) if document.donnee_specifique
        end
      end

      def build_donnee_reguliere(xml, donnee_reguliere)
        xml.donnee_reguliere do
          build_destinataire(xml, donnee_reguliere.destinataire) if donnee_reguliere.destinataire
        end
      end

      def build_destinataire(xml, destinataire)
        attrs = build_attributes(destinataire, Schema::DESTINATAIRE)
        xml.destinataire(attrs) do
          build_personnes(xml, destinataire.personnes)
          build_contrats(xml, destinataire.contrats)
        end
      end

      def build_personnes(xml, personnes)
        return if personnes.empty?

        xml.personnes do
          personnes.each do |personne|
            attrs = build_attributes(personne, Schema::PERSONNE)
            xml.personne(attrs)
          end
        end
      end

      def build_contrats(xml, contrats)
        return if contrats.empty?

        xml.contrats do
          contrats.each { |contrat| build_contrat(xml, contrat) }
        end
      end

      def build_contrat(xml, contrat)
        attrs = build_attributes(contrat, Schema::CONTRAT)
        xml.contrat(attrs) do
          build_roles(xml, contrat.roles)
          build_support_composants(xml, contrat.support_composants)
          build_evt_globaux(xml, contrat.evt_globaux)
          build_basket_links(xml, contrat.basket_links)
        end
      end

      def build_roles(xml, roles)
        return if roles.empty?

        xml.roles do
          roles.each do |role|
            attrs = build_attributes(role, Schema::ROLE)
            xml.role(attrs)
          end
        end
      end

      def build_support_composants(xml, supports)
        return if supports.empty?

        xml.support_composants do
          supports.each do |support|
            attrs = build_attributes(support, Schema::SUPPORT_COMPOSANT)
            xml.support_composant(attrs)
          end
        end
      end

      def build_evt_globaux(xml, events)
        return if events.empty?

        xml.evt_globaux do
          events.each { |event| build_evt_global(xml, event) }
        end
      end

      def build_evt_global(xml, event)
        attrs = build_attributes(event, Schema::EVT_GLOBAL)
        xml.evt_global(attrs) do
          build_evt_details(xml, event.evt_details)
        end
      end

      def build_evt_details(xml, details)
        return if details.empty?

        xml.evt_details do
          details.each do |detail|
            attrs = build_attributes(detail, Schema::EVT_DETAIL)
            xml.evt_detail(attrs)
          end
        end
      end

      def build_basket_links(xml, links)
        return if links.empty?

        xml.basket_links do
          links.each do |link|
            attrs = build_attributes(link, Schema::BASKET_LINK)
            xml.basket_link(attrs)
          end
        end
      end

      def build_donnee_specifique(xml, donnee_specifique)
        xml.donnee_specifique do
          build_produits(xml, donnee_specifique.produits)
          build_fournisseurs(xml, donnee_specifique.fournisseurs_consommes)
          build_intermediaires(xml, donnee_specifique.intermediaires_consommes)
          build_supports_info(xml, donnee_specifique.supports_info_gen_consommes)
          build_codes_categorisation(xml, donnee_specifique.codes_categorisation_support)
          build_codes_evenement(xml, donnee_specifique.codes_evenement_expediteur)
        end
      end

      def build_produits(xml, produits)
        produits.each do |produit|
          attrs = build_attributes(produit, Schema::PRODUIT)
          xml.produit(attrs)
        end
      end

      def build_fournisseurs(xml, fournisseurs)
        fournisseurs.each do |fournisseur|
          attrs = build_attributes(fournisseur, Schema::FOURNISSEUR)
          xml.fournisseur_consomme(attrs)
        end
      end

      def build_intermediaires(xml, intermediaires)
        intermediaires.each do |intermediaire|
          attrs = build_attributes(intermediaire, Schema::INTERMEDIAIRE)
          xml.intermediaire_consomme(attrs)
        end
      end

      def build_supports_info(xml, supports)
        supports.each do |support|
          attrs = build_attributes(support, Schema::SUPPORT_INFO)
          xml.support_info_gen_consomme(attrs)
        end
      end

      def build_codes_categorisation(xml, codes)
        codes.each do |code|
          attrs = build_attributes(code, Schema::CODE_CATEGORISATION)
          xml.code_categorisation_support(attrs)
        end
      end

      def build_codes_evenement(xml, codes)
        codes.each do |code|
          attrs = build_attributes(code, Schema::CODE_EVENEMENT)
          xml.code_evenement_expediteur(attrs)
        end
      end

      # Build XML attributes hash from object, excluding nil values
      def build_attributes(object, mapping)
        mapping.each_with_object({}) do |(ruby_attr, xml_attr), attrs|
          value = object.send(ruby_attr)
          next if value.nil?

          attrs[xml_attr] = format_value(value)
        end
      end

      # Format value for XML output
      def format_value(value)
        case value
        when BigDecimal
          # Format with 5 decimal places for monetary values
          format('%.5f', value)
        when Time
          value.strftime('%Y-%m-%dT%H:%M:%S.%3N')
        when Date
          value.strftime('%Y-%m-%d')
        when true
          'OUI'
        when false
          'NON'
        else
          value.to_s
        end
      end
    end
  end
end
