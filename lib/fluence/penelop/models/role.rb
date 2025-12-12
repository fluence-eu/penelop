# frozen_string_literal: true

module Fluence
  module Penelop
    module Models
      # Represents a role on a contract (subscriber, insured, beneficiary, etc.)
      # Role codes can be combined with spaces (e.g., 'A S' = Assuré + Souscripteur)
      class Role < Base
        # Individual role code meanings
        CODES = {
          'S' => :subscriber,       # Souscripteur
          'A' => :insured,          # Assuré
          'B' => :beneficiary,      # Bénéficiaire
          'CO' => :co_subscriber,   # Co-souscripteur
          'CA' => :co_insured,      # Co-assuré
          'U' => :usufructuary,     # Usufruitier
          'N' => :bare_owner,       # Nu-propriétaire
          'PP' => :full_owner,      # Pleine Propriété
          'G' => :manager           # Gestionnaire
        }.freeze

        attribute :id_role, type: :string
        attribute :ref_id_personne, type: :string
        attribute :code_role, type: :string, inspect: true

        # Relations
        belongs_to :personne, foreign_key: :ref_id_personne, finder: :find_personne

        # Returns array of individual role codes
        # e.g., 'A S' returns ['A', 'S']
        def role_codes
          return [] if code_role.nil?

          code_role.split(/\s+/)
        end

        # Returns array of symbolic role types
        # e.g., 'A S' returns [:insured, :subscriber]
        def role_types
          role_codes.map { |code| CODES[code] }.compact
        end

        # Check if this role includes a specific code
        def has_role?(code) # rubocop:disable Naming/PredicatePrefix
          role_codes.include?(code.to_s.upcase)
        end

        # Check if this includes subscriber role
        def subscriber?
          has_role?('S')
        end

        # Check if this includes insured role
        def insured?
          has_role?('A')
        end

        # Check if this is a beneficiary
        def beneficiary?
          has_role?('B')
        end

        # Check if this includes co-subscriber role
        def co_subscriber?
          has_role?('CO')
        end

        # Check if this includes co-insured role
        def co_insured?
          has_role?('CA')
        end

        # Check if this includes usufructuary role
        def usufructuary?
          has_role?('U')
        end

        # Check if this includes bare owner role
        def bare_owner?
          has_role?('N')
        end

        # Check if this includes full owner role
        def full_owner?
          has_role?('PP')
        end

        # Check if this includes manager role
        def manager?
          has_role?('G')
        end

        # Check if this role has multiple combined roles
        def combined?
          role_codes.length > 1
        end
      end
    end
  end
end
