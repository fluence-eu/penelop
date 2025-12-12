# frozen_string_literal: true

module Fluence
  module Penelop
    module Models
      # Represents an event code from the sender
      class CodeEvenementExpediteur < Base
        attribute :id_code_evt_expediteur, type: :string
        attribute :libelle_court, type: :string
      end
    end
  end
end
