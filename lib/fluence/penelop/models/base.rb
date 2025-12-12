# frozen_string_literal: true

require 'bigdecimal'
require 'date'
require 'time'

module Fluence
  module Penelop
    module Models
      # Base class for all Penelop model objects.
      #
      # Provides a DSL for declaring attributes, associations, and relations,
      # with automatic type coercion and serialization support.
      #
      # @example Defining a model
      #   class Contrat < Base
      #     attribute :id_contrat, type: :string
      #     attribute :valeur_acquise, type: :decimal, inspect: true
      #     attribute :date_effet, type: :date
      #
      #     has_many :roles, class_name: 'Role'
      #     belongs_to :produit, foreign_key: :ref_id_produit, finder: :find_produit
      #   end
      #
      # @example Using delegation
      #   class Document < Base
      #     has_one :donnee_reguliere, class_name: 'DonneeReguliere'
      #     delegate :personnes, :contrats, to: :destinataire, default: []
      #   end
      #
      class Base
        # @return [Document, nil] Reference to the parent document for resolving relations
        attr_accessor :_document

        class << self
          # Define an attribute with optional type coercion
          # @param name [Symbol] attribute name
          # @param type [Symbol] type for coercion
          #   (:string, :integer, :decimal, :date, :time, :boolean)
          # @param default [Object] default value
          # @param inspect [Boolean] show in inspect output
          def attribute(name, type: nil, default: nil, inspect: false)
            attributes[name] = { type: type, default: default, inspect: inspect }
            inspect_attrs << name if inspect

            define_method(name) do
              instance_variable_get("@#{name}")
            end

            define_method("#{name}=") do |value|
              coerced = self.class.coerce_value(value, type)
              instance_variable_set("@#{name}", coerced)
            end
          end

          # Define a collection attribute (always an Array)
          # @param name [Symbol] collection name
          # @param of [Symbol, nil] element type (for documentation purposes)
          def collection(name, of: nil)
            collections[name] = { element_type: of }

            define_method(name) do
              instance_variable_get("@#{name}") || []
            end

            define_method("#{name}=") do |value|
              instance_variable_set("@#{name}", Array(value))
            end
          end

          # Define a has_one association (single nested object)
          # @param name [Symbol] association name
          # @param class_name [String, nil] the class name of the associated model
          def has_one(name, class_name: nil) # rubocop:disable Naming/PredicatePrefix
            associations[name] = { type: :has_one, class_name: class_name }

            define_method(name) do
              instance_variable_get("@#{name}")
            end

            define_method("#{name}=") do |value|
              instance_variable_set("@#{name}", value)
            end
          end

          # Define a has_many association (collection of nested objects)
          # @param name [Symbol] association name
          # @param class_name [String, nil] the class name of the associated models
          def has_many(name, class_name: nil) # rubocop:disable Naming/PredicatePrefix
            associations[name] = { type: :has_many, class_name: class_name }

            define_method(name) do
              instance_variable_get("@#{name}") || []
            end

            define_method("#{name}=") do |value|
              instance_variable_set("@#{name}", Array(value))
            end
          end

          # Delegate methods to another object
          # @param methods [Array<Symbol>] methods to delegate
          # @param to [Symbol] target object method
          # @param default [Object, Proc] value returned if target is nil (default: nil)
          # @example
          #   delegate :find_personne, :find_contrat, to: :destinataire
          #   delegate :personnes, to: :destinataire, default: []
          def delegate(*methods, to:, default: nil)
            methods.each do |method|
              define_method(method) do |*args, &block|
                target = send(to)
                return (default.respond_to?(:call) ? default.call : default) if target.nil?

                target.public_send(method, *args, &block)
              end
            end
          end

          # Define a belongs_to relation (resolved via ref_id_*)
          # @param name [Symbol] relation name (e.g., :fournisseur)
          # @param foreign_key [Symbol] the ref_id attribute (e.g., :ref_id_fournisseur)
          # @param finder [Symbol] the finder method on Document (e.g., :find_fournisseur)
          def belongs_to(name, foreign_key:, finder:)
            relations[name] = { foreign_key: foreign_key, finder: finder }

            define_method(name) do
              return nil unless _document
              return nil unless respond_to?(foreign_key)

              ref_id = send(foreign_key)
              return nil unless ref_id

              _document.send(finder, ref_id)
            end
          end

          def attributes
            @attributes ||= {}
          end

          def collections
            @collections ||= {}
          end

          def associations
            @associations ||= {}
          end

          def relations
            @relations ||= {}
          end

          def inspect_attrs
            @inspect_attrs ||= []
          end

          # Declare attributes to show in inspect
          # @example
          #   inspect_key :nom_patronymique, :prenoms, :date_naissance
          def inspect_key(*attrs)
            inspect_attrs.concat(attrs)
          end

          # Coerce a value to the specified type
          # @param value [Object] the value to coerce
          # @param type [Symbol, nil] the target type
          #   (:string, :integer, :decimal, :date, :time, :boolean)
          # @return [Object] the coerced value
          def coerce_value(value, type)
            return value if value.nil? || type.nil?

            case type
            when :string
              value.to_s
            when :integer
              value.to_i
            when :decimal, :bigdecimal
              coerce_to_decimal(value)
            when :date
              coerce_to_date(value)
            when :time, :datetime
              coerce_to_time(value)
            when :boolean
              coerce_to_boolean(value)
            else
              value
            end
          end

          private

          def coerce_to_decimal(value)
            case value
            when BigDecimal
              value
            when String
              BigDecimal(value.gsub(',', '.'))
            when Numeric
              BigDecimal(value, 15)
            else
              BigDecimal(value.to_s)
            end
          rescue ArgumentError
            nil
          end

          def coerce_to_date(value)
            case value
            when Date
              value
            when Time, DateTime
              value.to_date
            when String
              Date.parse(value)
            end
          rescue ArgumentError, TypeError
            nil
          end

          def coerce_to_time(value)
            case value
            when Time
              value
            when DateTime
              value.to_time
            when String
              Time.parse(value)
            end
          rescue ArgumentError, TypeError
            nil
          end

          def coerce_to_boolean(value)
            case value
            when true, false
              value
            when String
              %w[OUI YES TRUE 1].include?(value.upcase)
            when Integer
              value != 0
            else
              !!value
            end
          end
        end

        # Initialize a new model instance
        # @param attrs [Hash] attribute values to set
        def initialize(**attrs)
          # Set defaults first
          self.class.attributes.each do |name, config|
            default = config[:default]
            default_value = default.respond_to?(:call) ? default.call : default
            instance_variable_set("@#{name}", default_value) unless default_value.nil?
          end

          # Initialize collections to empty arrays
          self.class.collections.each_key do |name|
            instance_variable_set("@#{name}", [])
          end

          self.class.associations.each do |name, config|
            instance_variable_set("@#{name}", config[:type] == :has_many ? [] : nil)
          end

          # Apply provided attributes
          attrs.each do |key, value|
            setter = "#{key}="
            send(setter, value) if respond_to?(setter)
          end
        end

        # Convert the model to a hash representation
        # @return [Hash] serialized attributes, collections, and associations
        def to_h
          result = {}

          self.class.attributes.each_key do |name|
            value = send(name)
            result[name] = serialize_value(value) unless value.nil?
          end

          self.class.collections.each_key do |name|
            value = send(name)
            result[name] = value.map { |v| serialize_value(v) } unless value.empty?
          end

          self.class.associations.each do |name, config|
            value = send(name)
            if config[:type] == :has_many
              result[name] = value.map(&:to_h) unless value.empty?
            elsif value
              result[name] = value.to_h
            end
          end

          result
        end

        # Compare equality based on serialized attributes
        # @param other [Base] another model instance
        # @return [Boolean] true if models have the same attributes
        def ==(other)
          return false unless other.is_a?(self.class)

          to_h == other.to_h
        end

        alias eql? ==

        def hash
          to_h.hash
        end

        # Generate a readable inspect output
        # Shows the class name, ID, key attributes, and collection counts.
        # Excludes _document reference to avoid infinite recursion.
        # @return [String] human-readable representation
        def inspect
          attrs = []

          # Add primary identifier if present
          id_attr = self.class.attributes.keys.find { |k| k.to_s.start_with?('id_') }
          if id_attr && (id_val = send(id_attr))
            attrs << "#{id_attr}: #{id_val.inspect}"
          end

          # Add model-specific key attributes
          self.class.inspect_attrs.each do |attr|
            if self.class.attributes.key?(attr) && (val = send(attr))
              attrs << "#{attr}: #{val.inspect}"
            end
          end

          # Add counts for collections
          self.class.associations.each do |name, config|
            next unless config[:type] == :has_many

            count = send(name).size
            attrs << "#{name}: #{count}" if count.positive?
          end

          "#<#{self.class.name.split('::').last} #{attrs.join(', ')}>"
        end

        # Parse info_complementaire attribute into a hash
        #
        # Supports formats:
        # - key=value;key2=value2; (semicolon-separated key-value pairs)
        # - key=value (single key-value)
        # - plain text (returned as { value: text })
        #
        # Values are automatically coerced:
        # - "42" → Integer
        # - "3.14" → BigDecimal
        # - "OUI"/"NON" → true/false
        #
        # @return [Hash] parsed key-value pairs
        # @example
        #   contrat.info_complementaire = "type=UC;count=5"
        #   contrat.parsed_info # => { type: "UC", count: 5 }
        def parsed_info
          return {} unless respond_to?(:info_complementaire) && info_complementaire

          text = info_complementaire.to_s.strip
          return {} if text.empty?

          # Try to parse as key-value pairs
          if text.include?('=')
            parse_key_value_pairs(text)
          else
            # Plain text value
            { value: text }
          end
        end

        private

        # Parse key-value pairs from info_complementaire
        def parse_key_value_pairs(text)
          result = {}

          # Split by semicolon, handling edge cases
          pairs = text.split(';').map(&:strip).reject(&:empty?)

          pairs.each do |pair|
            # Handle key=value format
            if pair.include?('=')
              key, value = pair.split('=', 2)
              key = key.strip.downcase.gsub(/[^a-z0-9_]/, '_') # Normalize key
              value = value&.strip

              # Skip empty values
              next if value.nil? || value.empty?

              # Try to coerce value types
              result[key.to_sym] = coerce_info_value(value)
            else
              # Handle standalone values (append to existing or create array)
              result[:extra] ||= []
              result[:extra] << pair
            end
          end

          result
        end

        # Coerce info_complementaire values to appropriate types
        def coerce_info_value(value)
          return nil if value.nil? || value.empty?

          # Remove surrounding quotes
          value = value.gsub(/\A['"]|['"]\z/, '')

          # Boolean
          return true if value.casecmp('true').zero? || value.casecmp('oui').zero?
          return false if value.casecmp('false').zero? || value.casecmp('non').zero?

          # Numeric (integer or decimal)
          if value.match?(/\A-?\d+\z/)
            value.to_i
          elsif value.match?(/\A-?\d+[.,]\d+\z/)
            BigDecimal(value.gsub(',', '.'))
          else
            value
          end
        end

        def serialize_value(value)
          case value
          when Base
            value.to_h
          when BigDecimal
            value.to_s('F')
          when Date
            value.iso8601
          when Time
            value.iso8601(3)
          else
            value
          end
        end
      end
    end
  end
end
