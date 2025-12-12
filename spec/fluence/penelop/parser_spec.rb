# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Fluence::Penelop::Parser do
  let(:parser) { described_class.new }

  describe '#parse' do
    context 'with valid XML' do
      let(:xml) { load_fixture('valid_v1.xml') }

      it 'returns a Document object' do
        doc = parser.parse(xml)
        expect(doc).to be_a(Fluence::Penelop::Document)
      end

      it 'parses document attributes' do
        doc = parser.parse(xml)
        expect(doc.version_penelop).to eq(1)
        expect(doc.build_penelop).to eq(22)
        expect(doc.expediteur).to eq('#TEST')
      end

      it 'parses date_creation as Time' do
        doc = parser.parse(xml)
        expect(doc.date_creation).to be_a(Time)
        expect(doc.date_creation.year).to eq(2025)
      end

      it 'parses donnee_reguliere' do
        doc = parser.parse(xml)
        expect(doc.donnee_reguliere).to be_a(Fluence::Penelop::Models::DonneeReguliere)
      end

      it 'parses destinataire' do
        doc = parser.parse(xml)
        expect(doc.destinataire).to be_a(Fluence::Penelop::Models::Destinataire)
        expect(doc.destinataire.ref_id_intermediaire).to eq('12345')
      end

      it 'parses personnes' do
        doc = parser.parse(xml)
        expect(doc.personnes.size).to eq(3)
        personne = doc.personnes.first
        expect(personne.id_personne).to eq('P001')
        expect(personne.nom_patronymique).to eq('DUPONT')
        expect(personne.prenoms).to eq('Jean')
      end

      it 'parses contrats' do
        doc = parser.parse(xml)
        expect(doc.contrats.size).to eq(2)
        contrat = doc.contrats.first
        expect(contrat.id_contrat).to eq('C001')
        expect(contrat.num_contrat).to eq('AV-2025-001')
        expect(contrat.valeur_acquise).to eq(BigDecimal('150000'))
      end

      it 'parses roles within contrats' do
        doc = parser.parse(xml)
        contrat = doc.contrats.first
        expect(contrat.roles.size).to eq(2)
        role = contrat.roles.first
        expect(role.id_role).to eq('R001')
        expect(role.code_role).to eq('S')
      end

      it 'parses support_composants within contrats' do
        doc = parser.parse(xml)
        contrat = doc.contrats.first
        expect(contrat.support_composants.size).to eq(2)
        support = contrat.support_composants.first
        expect(support.id_support_composant).to eq('SC001')
        expect(support.valeur_cotation_euro).to eq(BigDecimal('125.50'))
      end

      it 'parses evt_globaux within contrats' do
        doc = parser.parse(xml)
        contrat = doc.contrats.first
        expect(contrat.evt_globaux.size).to eq(2)
        evt = contrat.evt_globaux.first
        expect(evt.id_evt_global).to eq('EVT001')
        expect(evt.code_type_evt_global).to eq('ENT')
      end

      it 'parses evt_details within evt_globaux' do
        doc = parser.parse(xml)
        evt = doc.contrats.first.evt_globaux.first
        expect(evt.evt_details.size).to eq(2)
        detail = evt.evt_details.first
        expect(detail.id_evt_detail).to eq('EVT001D1')
      end

      it 'parses donnee_specifique' do
        doc = parser.parse(xml)
        expect(doc.donnee_specifique).to be_a(Fluence::Penelop::Models::DonneeSpecifique)
      end

      it 'parses produits' do
        doc = parser.parse(xml)
        expect(doc.produits.size).to eq(2)
        produit = doc.produits.first
        expect(produit.id_produit).to eq('PROD01')
        expect(produit.designation).to eq('Assurance Vie Multisupport')
      end

      it 'parses fournisseurs_consommes' do
        doc = parser.parse(xml)
        fournisseurs = doc.donnee_specifique.fournisseurs_consommes
        expect(fournisseurs.size).to eq(1)
        expect(fournisseurs.first.id_fournisseur).to eq('FOURN01')
      end

      it 'parses supports_info_gen_consommes' do
        doc = parser.parse(xml)
        supports = doc.donnee_specifique.supports_info_gen_consommes
        expect(supports.size).to eq(3)
        expect(supports.first.code_courant).to eq('FR0010135103')
      end
    end

    context 'with complex XML' do
      let(:xml) { load_fixture('valid_complex.xml') }

      it 'parses document with hierarchie recursive' do
        doc = parser.parse(xml)
        expect(doc.version_penelop).to eq(1)
        expect(doc.flag_option_hierarchie_recursive).to eq('OUI')
      end

      it 'parses complex evt_globaux with multiple details' do
        doc = parser.parse(xml)
        arv_event = doc.contrats.first.evt_globaux.find { |e| e.code_type_evt_global == 'ARV' }
        expect(arv_event).not_to be_nil
        expect(arv_event.evt_details.size).to eq(3)
      end
    end

    context 'with empty document' do
      let(:xml) { load_fixture('empty.xml') }

      it 'parses empty document' do
        doc = parser.parse(xml)
        expect(doc.version_penelop).to eq(1)
        expect(doc.personnes).to be_empty
        expect(doc.contrats).to be_empty
      end
    end

    context 'with invalid XML' do
      it 'raises InvalidFormatError for non-penelop root' do
        xml = '<?xml version="1.0"?><other></other>'
        expect { parser.parse(xml) }.to raise_error(Fluence::Penelop::InvalidFormatError)
      end

      it 'raises InvalidFormatError for empty XML' do
        expect { parser.parse('') }.to raise_error(Fluence::Penelop::InvalidFormatError)
      end

      it 'raises InvalidFormatError for nil' do
        expect { parser.parse(nil) }.to raise_error(Fluence::Penelop::InvalidFormatError)
      end
    end
  end

  describe '#parse_file' do
    it 'parses a file from path' do
      path = fixture_path('valid_v1.xml')
      doc = parser.parse_file(path)
      expect(doc).to be_a(Fluence::Penelop::Document)
      expect(doc.version_penelop).to eq(1)
    end

    it 'raises FileNotFoundError for missing file' do
      expect { parser.parse_file('/nonexistent/file.xml') }.to raise_error(Fluence::Penelop::FileNotFoundError)
    end
  end

  describe '#parse_io' do
    it 'parses from an IO object' do
      io = StringIO.new(load_fixture('valid_v1.xml'))
      doc = parser.parse_io(io)
      expect(doc).to be_a(Fluence::Penelop::Document)
    end
  end

  describe 'Fluence::Penelop.import' do
    it 'imports from XML string' do
      xml = load_fixture('valid_v1.xml')
      doc = Fluence::Penelop.import(xml)
      expect(doc).to be_a(Fluence::Penelop::Document)
    end

    it 'imports from file path' do
      path = fixture_path('valid_v1.xml')
      doc = Fluence::Penelop.import(path)
      expect(doc).to be_a(Fluence::Penelop::Document)
    end

    it 'imports from IO object' do
      io = StringIO.new(load_fixture('valid_v1.xml'))
      doc = Fluence::Penelop.import(io)
      expect(doc).to be_a(Fluence::Penelop::Document)
    end
  end

  describe 'round-trip' do
    it 'can parse serialized output' do
      # Create a document
      original = Fluence::Penelop::Document.new(
        version_penelop: 1,
        build_penelop: 1,
        date_creation: Time.new(2025, 1, 1, 12, 0, 0),
        expediteur: '#ROUNDTRIP'
      )

      personne = Fluence::Penelop::Personne.new(
        id_personne: 'P1',
        nom_patronymique: 'TEST'
      )

      contrat = Fluence::Penelop::Contrat.new(
        id_contrat: 'C1',
        num_contrat: 'TEST-001',
        valeur_acquise: BigDecimal('1000')
      )

      destinataire = Fluence::Penelop::Destinataire.new(ref_id_intermediaire: '1')
      destinataire.personnes = [personne]
      destinataire.contrats = [contrat]

      donnee_reguliere = Fluence::Penelop::DonneeReguliere.new
      donnee_reguliere.destinataire = destinataire

      original.donnee_reguliere = donnee_reguliere

      # Serialize
      xml = Fluence::Penelop.export(original)

      # Parse
      parsed = Fluence::Penelop.import(xml)

      # Verify
      expect(parsed.version_penelop).to eq(original.version_penelop)
      expect(parsed.expediteur).to eq(original.expediteur)
      expect(parsed.personnes.first.id_personne).to eq('P1')
      expect(parsed.contrats.first.num_contrat).to eq('TEST-001')
    end

    it 'preserves decimal precision in round-trip' do
      original = Fluence::Penelop::Document.new(
        version_penelop: 1,
        build_penelop: 1,
        expediteur: '#TEST'
      )

      support = Fluence::Penelop::SupportComposant.new(
        id_support_composant: 'S1',
        valeur_cotation_euro: BigDecimal('123.45678'),
        nombre_de_parts: BigDecimal('999.12345')
      )

      contrat = Fluence::Penelop::Contrat.new(
        id_contrat: 'C1',
        num_contrat: 'N1'
      )
      contrat.support_composants = [support]

      destinataire = Fluence::Penelop::Destinataire.new(ref_id_intermediaire: '1')
      destinataire.contrats = [contrat]

      donnee_reguliere = Fluence::Penelop::DonneeReguliere.new
      donnee_reguliere.destinataire = destinataire

      original.donnee_reguliere = donnee_reguliere

      xml = Fluence::Penelop.export(original)
      parsed = Fluence::Penelop.import(xml)

      parsed_support = parsed.contrats.first.support_composants.first
      # NOTE: serializer uses 5 decimal places
      expect(parsed_support.valeur_cotation_euro).to eq(BigDecimal('123.45678'))
    end
  end
end
