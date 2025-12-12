# frozen_string_literal: true

# Load all Penelop models
require_relative 'models/base'

# Reference data models
require_relative 'models/produit'
require_relative 'models/fournisseur_consomme'
require_relative 'models/intermediaire_consomme'
require_relative 'models/support_info_gen_consomme'
require_relative 'models/code_categorisation_support'
require_relative 'models/code_evenement_expediteur'

# Event models
require_relative 'models/evt_detail'
require_relative 'models/evt_global'

# Contract-related models
require_relative 'models/role'
require_relative 'models/support_composant'
require_relative 'models/basket_link'
require_relative 'models/contrat'

# Person model
require_relative 'models/personne'

# Container models
require_relative 'models/destinataire'
require_relative 'models/donnee_reguliere'
require_relative 'models/donnee_specifique'

# Root document model
require_relative 'models/document'

module Fluence
  module Penelop
    # Shorthand access to model classes
    Document = Models::Document
    DonneeReguliere = Models::DonneeReguliere
    DonneeSpecifique = Models::DonneeSpecifique
    Destinataire = Models::Destinataire
    Personne = Models::Personne
    Contrat = Models::Contrat
    Role = Models::Role
    SupportComposant = Models::SupportComposant
    EvtGlobal = Models::EvtGlobal
    EvtDetail = Models::EvtDetail
    Produit = Models::Produit
    FournisseurConsomme = Models::FournisseurConsomme
    IntermediaireConsomme = Models::IntermediaireConsomme
    SupportInfoGenConsomme = Models::SupportInfoGenConsomme
    BasketLink = Models::BasketLink
    CodeCategorisationSupport = Models::CodeCategorisationSupport
    CodeEvenementExpediteur = Models::CodeEvenementExpediteur
  end
end
