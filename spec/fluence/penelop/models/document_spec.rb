# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Fluence::Penelop::Document do
  let(:personne) do
    Fluence::Penelop::Personne.new(
      id_personne: 'P001',
      nom_patronymique: 'DUPONT',
      prenoms: 'Jean'
    )
  end

  let(:produit) do
    Fluence::Penelop::Produit.new(
      id_produit: 'PROD01',
      designation: 'Assurance Vie',
      code_type_produit: 'AVE'
    )
  end

  let(:support_info) do
    Fluence::Penelop::SupportInfoGenConsomme.new(
      id_support_info_generale: 'SUP001',
      code_courant: 'FR0010135103',
      origine_du_code_courant: 'ISIN',
      designation: 'Carmignac Patrimoine'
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
      valeur_acquise: BigDecimal('100000')
    )
  end

  let(:contrat) do
    c = Fluence::Penelop::Contrat.new(
      id_contrat: 'C001',
      num_contrat: 'AV-2025-001',
      ref_id_produit: 'PROD01',
      valeur_acquise: BigDecimal('150000'),
      code_etat_contrat: 'ENC'
    )
    c.roles = [role]
    c.support_composants = [support_composant]
    c
  end

  let(:destinataire) do
    d = Fluence::Penelop::Destinataire.new(ref_id_intermediaire: '12345')
    d.personnes = [personne]
    d.contrats = [contrat]
    d
  end

  let(:donnee_reguliere) do
    dr = Fluence::Penelop::DonneeReguliere.new
    dr.destinataire = destinataire
    dr
  end

  let(:donnee_specifique) do
    ds = Fluence::Penelop::DonneeSpecifique.new
    ds.produits = [produit]
    ds.supports_info_gen_consommes = [support_info]
    ds
  end

  let(:document) do
    doc = described_class.new(
      version_penelop: 1,
      build_penelop: 22,
      date_creation: Time.new(2025, 12, 5, 10, 30, 0),
      expediteur: '#TEST'
    )
    doc.donnee_reguliere = donnee_reguliere
    doc.donnee_specifique = donnee_specifique
    doc.setup_relations!
    doc
  end

  describe '#version_supported?' do
    it 'returns true for supported versions' do
      expect(document.version_supported?).to be true
    end

    it 'returns false for unsupported versions' do
      doc = described_class.new(version_penelop: 99)
      expect(doc.version_supported?).to be false
    end
  end

  describe '#personnes' do
    it 'returns all persons from destinataire' do
      expect(document.personnes).to eq([personne])
    end

    it 'returns empty array when no donnee_reguliere' do
      doc = described_class.new
      expect(doc.personnes).to eq([])
    end
  end

  describe '#contrats' do
    it 'returns all contracts from destinataire' do
      expect(document.contrats).to eq([contrat])
    end
  end

  describe '#find_personne' do
    it 'finds person by ID' do
      expect(document.find_personne('P001')).to eq(personne)
    end

    it 'returns nil for unknown ID' do
      expect(document.find_personne('UNKNOWN')).to be_nil
    end
  end

  describe '#find_contrat' do
    it 'finds contract by ID' do
      expect(document.find_contrat('C001')).to eq(contrat)
    end
  end

  describe '#find_produit' do
    it 'finds product by ID' do
      expect(document.find_produit('PROD01')).to eq(produit)
    end
  end

  describe '#find_support_info' do
    it 'finds support info by ID' do
      expect(document.find_support_info('SUP001')).to eq(support_info)
    end
  end

  describe '#total_valeur_acquise' do
    it 'calculates total portfolio value' do
      expect(document.total_valeur_acquise).to eq(BigDecimal('150000'))
    end
  end

  describe '#active_contrats' do
    it 'returns only active contracts' do
      expect(document.active_contrats).to eq([contrat])
    end
  end

  describe 'direct relations' do
    it 'resolves role to associated person' do
      document # ensure setup_relations! is called
      expect(role.personne).to eq(personne)
    end

    it 'resolves contract to associated product' do
      document # ensure setup_relations! is called
      expect(contrat.produit).to eq(produit)
    end
  end

  describe '#statistics' do
    it 'returns summary statistics' do
      stats = document.statistics
      expect(stats[:version]).to eq(1)
      expect(stats[:nombre_personnes]).to eq(1)
      expect(stats[:nombre_contrats]).to eq(1)
      expect(stats[:nombre_produits]).to eq(1)
      expect(stats[:contrats_actifs]).to eq(1)
    end
  end
end
