# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Fluence::Penelop::Serializer do
  let(:serializer) { described_class.new }

  let(:personne) do
    Fluence::Penelop::Personne.new(
      id_personne: 'P001',
      ref_personne: 'P001',
      nom_patronymique: 'DUPONT',
      prenoms: 'Jean',
      date_naissance: Date.new(1980, 5, 15),
      sexe: 'M',
      code_civilite: 'MON',
      adr_ligne1: '123 Rue de la Paix',
      code_postal: '75001',
      ville: 'Paris',
      pays: 'France'
    )
  end

  let(:role) do
    Fluence::Penelop::Role.new(
      id_role: 'R001',
      ref_id_personne: 'P001',
      code_role: 'S'
    )
  end

  let(:support_composant) do
    Fluence::Penelop::SupportComposant.new(
      id_support_composant: 'SC001',
      ref_id_support_info_generale: 'SUP001',
      valeur_cotation_euro: BigDecimal('125.50'),
      nombre_de_parts: BigDecimal('800'),
      montant_en_euro: BigDecimal('100400'),
      date_cotation: Date.new(2025, 12, 4),
      code_devise_cotation: 'EUR'
    )
  end

  let(:evt_detail) do
    Fluence::Penelop::EvtDetail.new(
      id_evt_detail: 'EVT001D1',
      ref_id_interne_support_info_generale: 'SUP001',
      valeur_cotation_euro: BigDecimal('100'),
      nombre_de_parts: BigDecimal('500'),
      montant_en_euro: BigDecimal('50000'),
      date_cotation: Date.new(2020, 1, 15),
      code_devise_cotation: 'EUR'
    )
  end

  let(:evt_global) do
    evt = Fluence::Penelop::EvtGlobal.new(
      id_evt_global: 'EVT001',
      code_type_evt_global: 'ENT',
      date_reception_demande: Date.new(2020, 1, 15),
      date_effet_evt: Date.new(2020, 1, 15),
      montant_total_brut: BigDecimal('100000'),
      montant_total_net: BigDecimal('100000'),
      code_statut_evt: 'VAL',
      ordre: 1
    )
    evt.evt_details = [evt_detail]
    evt
  end

  let(:contrat) do
    c = Fluence::Penelop::Contrat.new(
      id_contrat: 'C001',
      num_contrat: 'AV-2025-001',
      ref_id_produit: 'PROD01',
      date_effet_contrat: Date.new(2020, 1, 15),
      valeur_acquise: BigDecimal('150000'),
      code_etat_contrat: 'ENC',
      code_regime_fiscal: 'ASV',
      devise_de_reference: 'EUR'
    )
    c.roles = [role]
    c.support_composants = [support_composant]
    c.evt_globaux = [evt_global]
    c
  end

  let(:destinataire) do
    d = Fluence::Penelop::Destinataire.new(
      ref_id_intermediaire: '12345',
      date_debut_historique: Date.new(2025, 12, 1),
      date_fin_historique: Date.new(2025, 12, 5)
    )
    d.personnes = [personne]
    d.contrats = [contrat]
    d
  end

  let(:donnee_reguliere) do
    dr = Fluence::Penelop::DonneeReguliere.new
    dr.destinataire = destinataire
    dr
  end

  let(:produit) do
    Fluence::Penelop::Produit.new(
      id_produit: 'PROD01',
      ref_id_fournisseur: 'FOURN01',
      designation: 'Assurance Vie Multisupport',
      code_type_produit: 'AVE',
      flag_multisupport: 'OUI'
    )
  end

  let(:fournisseur) do
    Fluence::Penelop::FournisseurConsomme.new(
      id_fournisseur: 'FOURN01',
      libelle_court: 'AssurVie SA'
    )
  end

  let(:support_info) do
    Fluence::Penelop::SupportInfoGenConsomme.new(
      id_support_info_generale: 'SUP001',
      ref_id_fournisseur: 'FOURN01',
      origine_du_code_courant: 'ISIN',
      code_courant: 'FR0010135103',
      designation: 'Carmignac Patrimoine',
      code_devise_cotation: 'EUR'
    )
  end

  let(:donnee_specifique) do
    ds = Fluence::Penelop::DonneeSpecifique.new
    ds.produits = [produit]
    ds.fournisseurs_consommes = [fournisseur]
    ds.supports_info_gen_consommes = [support_info]
    ds
  end

  let(:document) do
    doc = Fluence::Penelop::Document.new(
      version_penelop: 1,
      build_penelop: 22,
      date_creation: Time.new(2025, 12, 5, 10, 30, 0),
      expediteur: '#TEST'
    )
    doc.donnee_reguliere = donnee_reguliere
    doc.donnee_specifique = donnee_specifique
    doc
  end

  describe '#serialize' do
    it 'returns a valid XML string' do
      xml = serializer.serialize(document)
      expect(xml).to start_with('<?xml')
      expect(xml).to include('<penelop')
      expect(xml).to include('</penelop>')
    end

    it 'includes document attributes' do
      xml = serializer.serialize(document)
      expect(xml).to include('version_penelop="1"')
      expect(xml).to include('build_penelop="22"')
      expect(xml).to include('expediteur="#TEST"')
    end

    it 'includes donnee_reguliere section' do
      xml = serializer.serialize(document)
      expect(xml).to include('<donnee_reguliere>')
      expect(xml).to include('</donnee_reguliere>')
    end

    it 'includes destinataire with attributes' do
      xml = serializer.serialize(document)
      expect(xml).to include('<destinataire')
      expect(xml).to include('ref_ID_intermediaire="12345"')
    end

    it 'includes personnes' do
      xml = serializer.serialize(document)
      expect(xml).to include('<personnes>')
      expect(xml).to include('<personne')
      expect(xml).to include('ID_personne="P001"')
      expect(xml).to include('nom_patronymique="DUPONT"')
    end

    it 'includes contrats' do
      xml = serializer.serialize(document)
      expect(xml).to include('<contrats>')
      expect(xml).to include('<contrat')
      expect(xml).to include('ID_contrat="C001"')
      expect(xml).to include('num_contrat="AV-2025-001"')
    end

    it 'includes roles within contrat' do
      xml = serializer.serialize(document)
      expect(xml).to include('<roles>')
      expect(xml).to include('<role')
      expect(xml).to include('ID_role="R001"')
      expect(xml).to include('code_role="S"')
    end

    it 'includes support_composants within contrat' do
      xml = serializer.serialize(document)
      expect(xml).to include('<support_composants>')
      expect(xml).to include('<support_composant')
      expect(xml).to include('ID_support_composant="SC001"')
    end

    it 'includes evt_globaux within contrat' do
      xml = serializer.serialize(document)
      expect(xml).to include('<evt_globaux>')
      expect(xml).to include('<evt_global')
      expect(xml).to include('ID_evt_global="EVT001"')
    end

    it 'includes evt_details within evt_global' do
      xml = serializer.serialize(document)
      expect(xml).to include('<evt_details>')
      expect(xml).to include('<evt_detail')
      expect(xml).to include('ID_evt_detail="EVT001D1"')
    end

    it 'includes donnee_specifique section' do
      xml = serializer.serialize(document)
      expect(xml).to include('<donnee_specifique>')
      expect(xml).to include('</donnee_specifique>')
    end

    it 'includes produits' do
      xml = serializer.serialize(document)
      expect(xml).to include('<produit')
      expect(xml).to include('ID_produit="PROD01"')
      expect(xml).to include('designation="Assurance Vie Multisupport"')
    end

    it 'includes fournisseur_consomme' do
      xml = serializer.serialize(document)
      expect(xml).to include('<fournisseur_consomme')
      expect(xml).to include('ID_fournisseur="FOURN01"')
    end

    it 'includes support_info_gen_consomme' do
      xml = serializer.serialize(document)
      expect(xml).to include('<support_info_gen_consomme')
      expect(xml).to include('ID_support_info_generale="SUP001"')
      expect(xml).to include('code_courant="FR0010135103"')
    end

    it 'formats decimal values correctly' do
      xml = serializer.serialize(document)
      expect(xml).to include('valeur_acquise="150000.00000"')
      expect(xml).to include('valeur_cotation_euro="125.50000"')
    end

    it 'formats date values correctly' do
      xml = serializer.serialize(document)
      expect(xml).to include('date_effet_contrat="2020-01-15"')
      expect(xml).to include('date_naissance="1980-05-15"')
    end

    it 'raises ArgumentError for nil document' do
      expect { serializer.serialize(nil) }.to raise_error(ArgumentError, 'Document cannot be nil')
    end
  end

  describe '#serialize with options' do
    it 'uses specified encoding' do
      serializer = described_class.new(encoding: 'ISO-8859-1')
      xml = serializer.serialize(document)
      expect(xml).to include('encoding="ISO-8859-1"')
    end

    it 'can disable pretty printing' do
      serializer = described_class.new(pretty: false)
      xml = serializer.serialize(document)
      # Without pretty printing, there should be minimal whitespace
      expect(xml).not_to include("\n  ")
    end
  end

  describe '#serialize_to_file' do
    it 'writes XML to file' do
      path = '/tmp/test_penelop_output.xml'
      serializer.serialize_to_file(document, path)
      expect(File.exist?(path)).to be true
      content = File.read(path)
      expect(content).to include('<penelop')
      FileUtils.rm_f(path)
    end
  end

  describe 'Fluence::Penelop.export' do
    it 'uses the Serializer' do
      xml = Fluence::Penelop.export(document)
      expect(xml).to include('<penelop')
      expect(xml).to include('version_penelop="1"')
    end
  end

  describe 'round-trip compatibility' do
    it 'produces valid XML that can be parsed by Nokogiri' do
      xml = serializer.serialize(document)
      doc = Nokogiri::XML(xml)
      expect(doc.errors).to be_empty
    end

    it 'preserves the root element structure' do
      xml = serializer.serialize(document)
      doc = Nokogiri::XML(xml)
      expect(doc.root.name).to eq('penelop')
      expect(doc.root['version_penelop']).to eq('1')
    end
  end
end
