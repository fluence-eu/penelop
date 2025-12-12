# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Fluence::Penelop::Models::Base do
  # Create a test subclass for testing
  let(:test_class) do
    Class.new(described_class) do
      attribute :name, type: :string
      attribute :count, type: :integer
      attribute :amount, type: :decimal
      attribute :created_at, type: :date
      attribute :updated_at, type: :time
      attribute :active, type: :boolean

      collection :tags

      has_one :parent
      has_many :children
    end
  end

  describe '.attribute' do
    it 'creates getter and setter methods' do
      instance = test_class.new
      instance.name = 'Test'
      expect(instance.name).to eq('Test')
    end

    it 'coerces string values' do
      instance = test_class.new(name: 123)
      expect(instance.name).to eq('123')
    end

    it 'coerces integer values' do
      instance = test_class.new(count: '42')
      expect(instance.count).to eq(42)
    end

    it 'coerces decimal values from string' do
      instance = test_class.new(amount: '123.45')
      expect(instance.amount).to eq(BigDecimal('123.45'))
    end

    it 'coerces decimal values from float' do
      instance = test_class.new(amount: 123.45)
      expect(instance.amount).to be_a(BigDecimal)
    end

    it 'coerces date values from string' do
      instance = test_class.new(created_at: '2025-12-05')
      expect(instance.created_at).to eq(Date.new(2025, 12, 5))
    end

    it 'coerces time values from string' do
      instance = test_class.new(updated_at: '2025-12-05T10:30:00')
      expect(instance.updated_at).to be_a(Time)
      expect(instance.updated_at.year).to eq(2025)
    end

    it 'coerces boolean values from string OUI' do
      instance = test_class.new(active: 'OUI')
      expect(instance.active).to be true
    end

    it 'coerces boolean values from string NON' do
      instance = test_class.new(active: 'NON')
      expect(instance.active).to be false
    end
  end

  describe '.collection' do
    it 'initializes as empty array' do
      instance = test_class.new
      expect(instance.tags).to eq([])
    end

    it 'accepts array values' do
      instance = test_class.new(tags: %w[a b c])
      expect(instance.tags).to eq(%w[a b c])
    end

    it 'wraps single values in array' do
      instance = test_class.new(tags: 'single')
      expect(instance.tags).to eq(['single'])
    end
  end

  describe '.has_one' do
    it 'initializes as nil' do
      instance = test_class.new
      expect(instance.parent).to be_nil
    end

    it 'accepts object values' do
      parent = test_class.new(name: 'Parent')
      instance = test_class.new(parent: parent)
      expect(instance.parent).to eq(parent)
    end
  end

  describe '.has_many' do
    it 'initializes as empty array' do
      instance = test_class.new
      expect(instance.children).to eq([])
    end

    it 'accepts array of objects' do
      child1 = test_class.new(name: 'Child 1')
      child2 = test_class.new(name: 'Child 2')
      instance = test_class.new(children: [child1, child2])
      expect(instance.children.size).to eq(2)
    end
  end

  describe '#to_h' do
    it 'returns hash representation' do
      instance = test_class.new(
        name: 'Test',
        count: 5,
        amount: BigDecimal('100.50')
      )
      hash = instance.to_h
      expect(hash[:name]).to eq('Test')
      expect(hash[:count]).to eq(5)
      expect(hash[:amount]).to eq('100.5')
    end

    it 'excludes nil values' do
      instance = test_class.new(name: 'Test')
      hash = instance.to_h
      expect(hash).to have_key(:name)
      expect(hash).not_to have_key(:count)
    end

    it 'serializes dates as ISO 8601' do
      instance = test_class.new(created_at: Date.new(2025, 12, 5))
      hash = instance.to_h
      expect(hash[:created_at]).to eq('2025-12-05')
    end
  end

  describe '#==' do
    it 'compares based on attributes' do
      instance1 = test_class.new(name: 'Test', count: 5)
      instance2 = test_class.new(name: 'Test', count: 5)
      expect(instance1).to eq(instance2)
    end

    it 'returns false for different attributes' do
      instance1 = test_class.new(name: 'Test1')
      instance2 = test_class.new(name: 'Test2')
      expect(instance1).not_to eq(instance2)
    end

    it 'returns false for different types' do
      instance = test_class.new(name: 'Test')
      expect(instance).not_to eq('Test')
    end
  end
end
