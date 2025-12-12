# frozen_string_literal: true

module Fluence
  module Penelop
    module Models
      # Container for regular/operational data
      class DonneeReguliere < Base
        has_one :destinataire, class_name: 'Destinataire'

        delegate :personnes, :contrats, to: :destinataire, default: []
        delegate :find_personne, :find_contrat, to: :destinataire
      end
    end
  end
end
