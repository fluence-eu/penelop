# frozen_string_literal: true

module Fluence
  module Penelop
    # Centralized schema definitions for Penelop XML attribute mappings.
    #
    # This module defines the bidirectional mapping between Ruby model attributes
    # (snake_case) and XML attribute names (various cases). These mappings are used
    # by both {Parser} and {Serializer} to ensure consistency.
    #
    # Each constant is a Hash mapping Ruby attribute names (symbols) to XML
    # attribute names (strings).
    #
    # @example Using mappings for serialization
    #   Schema::CONTRAT[:valeur_acquise]  # => "valeur_acquise"
    #   Schema::CONTRAT[:ref_id_produit]  # => "ref_ID_produit"
    #
    # @example Inverting for parsing
    #   inverted = Schema.invert(Schema::CONTRAT)
    #   inverted['ref_ID_produit']  # => :ref_id_produit
    #
    # @see Parser uses inverted mappings to parse XML → Ruby
    # @see Serializer uses direct mappings for Ruby → XML
    module Schema
      # Document root attributes
      DOCUMENT = {
        version_penelop: 'version_penelop',
        build_penelop: 'build_penelop',
        build_donnees_references: 'build_donnees_references',
        date_creation: 'date_creation',
        identifiant_interne_fichier: 'identifiant_interne_fichier',
        expediteur: 'expediteur',
        flag_option_hierarchie_recursive: 'flag_option_hierarchie_recursive'
      }.freeze

      DESTINATAIRE = {
        ref_id_intermediaire: 'ref_ID_intermediaire',
        date_debut_historique: 'date_debut_historique_fichier',
        date_fin_historique: 'date_fin_historique_fichier'
      }.freeze

      PERSONNE = {
        id_personne: 'ID_personne',
        ref_personne: 'ref_personne',
        ref_personne_precedent: 'ref_personne_precedent',
        nom_patronymique: 'nom_patronymique',
        prenoms: 'prenoms',
        nom_d_usage: 'nom_d_usage',
        date_naissance: 'date_naissance',
        date_deces: 'date_deces',
        sexe: 'sexe',
        code_civilite: 'code_civilite',
        flag_pers_morale: 'flag_pers_morale',
        siren: 'siren',
        adr_ligne1: 'adr_ligne1',
        adr_ligne2: 'adr_ligne2',
        adr_ligne3: 'adr_ligne3',
        code_postal: 'code_postal',
        ville: 'ville',
        pays: 'pays',
        code_pays: 'code_pays',
        email_adresse_principale: 'email_adresse_principale',
        info_complementaire: 'info_complementaire',
        date_creation: 'date_creation'
      }.freeze

      CONTRAT = {
        id_contrat: 'ID_contrat',
        num_contrat: 'num_contrat',
        ancien_num_contrat: 'ancien_num_contrat',
        num_souscription: 'num_souscription',
        ref_id_produit: 'ref_ID_produit',
        ref_id_conseiller: 'ref_ID_conseiller',
        date_effet_contrat: 'date_effet_contrat',
        date_effet_fiscale: 'date_effet_fiscale',
        date_situation: 'date_situation',
        date_etat_contrat: 'date_etat_contrat',
        date_terme: 'date_terme',
        duree: 'duree',
        date_debut_historique_contrat: 'date_debut_historique_contrat',
        date_fin_historique_contrat: 'date_fin_historique_contrat',
        flag_resynchro_historique: 'flag_resynchro_historique',
        code_regime_fiscal: 'code_regime_fiscal',
        code_option_fiscale: 'code_option_fiscale',
        devise_de_reference: 'devise_de_reference',
        devise_de_communication: 'devise_de_communication',
        code_etat_contrat: 'code_etat_contrat',
        code_mode_gestion: 'code_mode_gestion',
        code_mandat_gestion: 'code_mandat_gestion',
        vp_periodicite: 'VP_periodicite',
        flag_multisupport: 'flag_multisupport',
        flag_demembrement: 'flag_demembrement',
        flag_nantissement: 'flag_nantissement',
        flag_beneficiaire_acceptant: 'flag_beneficiaire_acceptant',
        type_adresse: 'type_adresse',
        adr_ligne1: 'adr_ligne1',
        adr_ligne2: 'adr_ligne2',
        adr_ligne4: 'adr_ligne4',
        code_postal: 'code_postal',
        ville: 'ville',
        pays: 'pays',
        iban: 'iban',
        bic: 'bic',
        titulaire: 'titulaire',
        valeur_acquise: 'valeur_acquise',
        valeur_acquise_date: 'valeur_acquise_date',
        valeur_rachat: 'valeur_rachat',
        valeur_rachat_date: 'valeur_rachat_date',
        montant_a_terme: 'montant_a_terme',
        somme_versements: 'somme_versements',
        somme_rachats: 'somme_rachats',
        rpp_montant_unitaire: 'RPP_montant_unitaire',
        vp_montant_unitaire: 'VP_montant_unitaire',
        avances_en_cours: 'avances_en_cours',
        dont_interets_sur_avance: 'dont_interets_sur_avance',
        somme_avances: 'somme_avances',
        somme_remboursement_avances: 'somme_remboursement_avances',
        cumul_cession_annee_anterieure: 'cumul_cession_annee_anterieure',
        info_complementaire: 'info_complementaire'
      }.freeze

      ROLE = {
        id_role: 'ID_role',
        ref_id_personne: 'ref_ID_personne',
        code_role: 'code_role'
      }.freeze

      SUPPORT_COMPOSANT = {
        id_support_composant: 'ID_support_composant',
        ref_id_support_info_generale: 'ref_ID_support_info_generale',
        isin_support_info_generale: 'ISIN_support_info_generale',
        ref_id_regroupement: 'ref_ID_regroupement',
        flag_mandat_gestion: 'flag_mandat_gestion',
        valeur_cotation_euro: 'valeur_cotation_euro',
        nombre_de_parts: 'nombre_de_parts',
        montant_en_euro: 'montant_en_euro',
        montant_dans_la_devise: 'montant_dans_la_devise',
        montant_dans_la_dref: 'montant_dans_la_dref',
        date_cotation: 'date_cotation',
        date_valorisation: 'date_valorisation',
        date_conversion: 'date_conversion',
        code_devise_cotation: 'code_devise_cotation',
        taux_conversion_devise: 'taux_conversion_devise',
        taux_conversion_dref_devise: 'taux_conversion_dref_devise',
        coupon_couru: 'coupon_couru',
        flag_coupon_couru_inclus: 'flag_coupon_couru_inclus',
        indicateur_de_pmv: 'indicateur_de_PMV',
        code_ref_calcul_indicateur: 'code_ref_calcul_indicateur',
        flag_quantite_exprimee_en_montant: 'flag_quantite_exprimee_en_montant',
        info_complementaire: 'info_complementaire'
      }.freeze

      EVT_GLOBAL = {
        id_evt_global: 'ID_evt_global',
        ref_expediteur_evt_global: 'ref_expediteur_evt_global',
        code_expediteur_evt_global: 'code_expediteur_evt_global',
        id_evt_global_annule: 'ID_evt_global_annule',
        code_type_evt_global: 'code_type_evt_global',
        code_soustype_evt_global: 'code_soustype_evt_global',
        code_statut_evt: 'code_statut_evt',
        ordre: 'ordre',
        date_reception_demande: 'date_reception_demande',
        date_derniere_modification: 'date_derniere_modification',
        date_effet_evt: 'date_effet_evt',
        date_debut_ref_periode: 'date_debut_ref_periode',
        date_fin_ref_periode: 'date_fin_ref_periode',
        montant_total_brut: 'montant_total_brut',
        montant_total_net: 'montant_total_net',
        montant_total_frais: 'montant_total_frais',
        taux_frais_evt_global: 'taux_frais_evt_global',
        montant_frais_lies_evt_detail: 'montant_frais_lies_evt_detail',
        plus_value_taxable: 'plus_value_taxable',
        prelvts_sociaux: 'prelvts_sociaux',
        prelvts_fiscaux: 'prelvts_fiscaux',
        commentaires: 'commentaires'
      }.freeze

      EVT_DETAIL = {
        id_evt_detail: 'ID_evt_detail',
        ref_id_interne_support_info_generale: 'ref_ID_interne_support_info_generale',
        isin_support_info_generale: 'ISIN_support_info_generale',
        valeur_cotation_euro: 'valeur_cotation_euro',
        valeur_cotation_dref: 'valeur_cotation_dref',
        nombre_de_parts: 'nombre_de_parts',
        montant_en_euro: 'montant_en_euro',
        montant_en_dref: 'montant_en_dref',
        montant_dans_la_devise: 'montant_dans_la_devise',
        montant_frais_evt_detail_euro: 'montant_frais_evt_detail_euro',
        montant_frais_evt_detail_dref: 'montant_frais_evt_detail_dref',
        date_cotation: 'date_cotation',
        date_conversion: 'date_conversion',
        date_d_execution: 'date_d_execution',
        code_devise_cotation: 'code_devise_cotation',
        taux_conversion_devise: 'taux_conversion_devise',
        info_complementaire: 'info_complementaire'
      }.freeze

      PRODUIT = {
        id_produit: 'ID_produit',
        ref_id_fournisseur: 'ref_ID_fournisseur',
        designation: 'designation',
        code_type_produit: 'code_type_produit',
        code_regime_fiscal: 'code_regime_fiscal',
        code_interne_produit: 'code_interne_produit',
        flag_multisupport: 'flag_multisupport'
      }.freeze

      FOURNISSEUR = {
        id_fournisseur: 'ID_fournisseur',
        libelle_court: 'Libelle_court',
        libelle_long: 'Libelle_long',
        info_complementaire: 'info_complementaire'
      }.freeze

      INTERMEDIAIRE = {
        id_intermediaire: 'ID_intermediaire',
        code_interne1: 'code_interne1',
        code_interne1_precedent: 'code_interne1_precedent',
        code_interne2: 'code_interne2',
        code_interne3: 'code_interne3',
        denomination: 'denomination',
        nom: 'nom',
        code_civilite: 'code_civilite',
        siren: 'siren',
        orias: 'orias',
        date_creation: 'date_creation'
      }.freeze

      SUPPORT_INFO = {
        id_support_info_generale: 'ID_support_info_generale',
        ref_id_fournisseur: 'ref_ID_fournisseur',
        ref_id_categorisation_support: 'ref_ID_categorisation_support',
        origine_du_code_courant: 'origine_du_code_courant',
        code_courant: 'code_courant',
        origine_du_code_precedent: 'origine_du_code_precedent',
        code_precedent: 'code_precedent',
        designation: 'designation',
        societe_de_gestion: 'societe_de_gestion',
        code_devise_cotation: 'code_devise_cotation',
        flag_mode_de_cotation: 'flag_mode_de_cotation',
        nominal: 'nominal',
        date_fin_de_commercialisation: 'date_fin_de_commercialisation'
      }.freeze

      BASKET_LINK = {
        ref_id_contrat: 'ref_ID_contrat'
      }.freeze

      CODE_CATEGORISATION = {
        id_categorisation_support: 'ID_categorisation_support',
        libelle_court: 'Libelle_court'
      }.freeze

      CODE_EVENEMENT = {
        id_code_evt_expediteur: 'ID_code_evt_expediteur',
        libelle_court: 'Libelle_court'
      }.freeze

      class << self
        # Invert a schema mapping for parsing (XML -> Ruby)
        # @param mapping [Hash] Schema mapping (Ruby -> XML)
        # @return [Hash] Inverted mapping (XML -> Ruby)
        def invert(mapping)
          mapping.to_h { |ruby_attr, xml_attr| [xml_attr, ruby_attr] }.freeze
        end
      end
    end
  end
end
