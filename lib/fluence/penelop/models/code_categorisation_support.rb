# frozen_string_literal: true

module Fluence
  module Penelop
    module Models
      # Represents a support categorization code
      class CodeCategorisationSupport < Base
        attribute :id_categorisation_support, type: :string
        attribute :libelle_court, type: :string, inspect: true
      end
    end
  end
end
