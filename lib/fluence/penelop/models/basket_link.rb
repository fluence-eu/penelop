# frozen_string_literal: true

module Fluence
  module Penelop
    module Models
      # Represents a link between contracts (used for grouped contracts)
      class BasketLink < Base
        attribute :ref_id_contrat, type: :string

        # Relations
        belongs_to :contrat, foreign_key: :ref_id_contrat, finder: :find_contrat
      end
    end
  end
end
