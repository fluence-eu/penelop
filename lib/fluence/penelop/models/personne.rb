# frozen_string_literal: true

module Fluence
  module Penelop
    module Models
      # Represents a physical or legal person
      class Personne < Base
        # Civility codes
        CIVILITES = {
          'MON' => :mister,
          'MME' => :madam,
          'MLE' => :miss,
          'STE' => :company,
          'AUT' => :other
        }.freeze

        # Identifiers
        attribute :id_personne, type: :string
        attribute :ref_personne, type: :string
        attribute :ref_personne_precedent, type: :string

        # Identity
        attribute :nom_patronymique, type: :string, inspect: true
        attribute :prenoms, type: :string, inspect: true
        attribute :nom_d_usage, type: :string
        attribute :date_naissance, type: :date, inspect: true
        attribute :date_deces, type: :date
        attribute :sexe, type: :string # M/F/I
        attribute :code_civilite, type: :string

        # Legal entity
        attribute :flag_pers_morale, type: :string # OUI/NON
        attribute :siren, type: :string

        # Address
        attribute :adr_ligne1, type: :string
        attribute :adr_ligne2, type: :string
        attribute :adr_ligne3, type: :string
        attribute :code_postal, type: :string
        attribute :ville, type: :string
        attribute :pays, type: :string
        attribute :code_pays, type: :string

        # Contact
        attribute :email_adresse_principale, type: :string

        # Metadata
        attribute :info_complementaire, type: :string
        attribute :date_creation, type: :time

        # Check if this is a legal entity (company)
        def legal_entity?
          flag_pers_morale == 'OUI' || sexe == 'I' || code_civilite == 'STE'
        end

        alias company? legal_entity?

        # Returns the display name
        def display_name
          if !legal_entity? && prenoms && nom_patronymique
            "#{prenoms} #{nom_d_usage || nom_patronymique}"
          else
            nom_patronymique
          end
        end

        # Returns the full name with civility
        def full_name
          civility_text = case code_civilite
                          when 'MON' then 'M.'
                          when 'MME' then 'Mme'
                          when 'MLE' then 'Mlle'
                          else ''
                          end

          [civility_text, display_name].reject(&:empty?).join(' ')
        end

        # Returns the formatted address
        def formatted_address
          lines = [adr_ligne1, adr_ligne2, adr_ligne3].compact.reject(&:empty?)
          lines << "#{code_postal} #{ville}".strip if code_postal || ville
          lines << pays if pays
          lines.join("\n")
        end

        # Check if person is deceased
        def deceased?
          !date_deces.nil?
        end

        # Calculate age from birth date (at death date if deceased, otherwise today)
        def age
          return nil unless date_naissance
          return nil if legal_entity?

          reference_date = date_deces || Date.today
          age = reference_date.year - date_naissance.year
          age -= 1 if reference_date < date_naissance + (age * 365.25).to_i
          age
        end

        # Returns the symbolic civility
        def civility
          CIVILITES[code_civilite] || :unknown
        end
      end
    end
  end
end
