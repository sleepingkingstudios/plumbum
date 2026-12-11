# frozen_string_literal: true

require 'plumbum/providers/delegate'
require 'plumbum/rspec/deferred/provider_examples'

RSpec.describe Plumbum::Providers::Delegate do
  include Plumbum::RSpec::Deferred::ProviderExamples

  subject(:delegate) { described_class.new(provider, **options, &default) }

  let(:provider) { nil }
  let(:options)  { {} }
  let(:default)  { nil }

  describe '.new' do
    it 'should define the constructor' do
      expect(described_class)
        .to be_constructible
        .with(0..1).arguments
        .and_any_keywords
        .and_a_block
    end

    describe 'with provider: an Object' do
      let(:provider) { Object.new.freeze }
      let(:error_message) do
        tools.assertions.error_message_for(
          :instance_of,
          as:       :provider,
          expected: Plumbum::Provider
        )
      end

      it 'should raise an exception' do
        expect { described_class.new(provider) }
          .to raise_error(ArgumentError, error_message)
      end
    end

    wrap_deferred 'should validate the options' do # rubocop:disable RSpec/EmptyExampleGroup
      define_method :call_method do |options|
        described_class.new(provider, **options)
      end
    end
  end

  context 'when configured with a plural provider' do
    let(:values)      { { 'option' => 'value', 'number' => 123 } }
    let(:valid_keys)  { values.keys }
    let(:valid_pairs) { values }
    let(:provider)    { Plumbum::ManyProvider.new(values:) }

    include_deferred 'should implement the Provider interface',
      has_options: false

    include_deferred 'should implement the plural Provider interface',
      has_options: false
  end

  context 'when configured with a singular provider' do
    let(:key)         { 'option' }
    let(:value)       { 'value' }
    let(:valid_key)   { key }
    let(:valid_pairs) { { key => value } }
    let(:provider)    { Plumbum::OneProvider.new(key, value:) }

    include_deferred 'should implement the Provider interface',
      has_options: false

    include_deferred 'should implement the singular Provider interface',
      has_options: false
  end

  describe '#get' do
    let(:invalid_key) { :invalid }

    define_method :call_method do |key|
      delegate.get(key)
    end

    it { expect(delegate).to respond_to(:get).with(1).argument }

    include_deferred 'should validate the key'

    describe 'with an invalid String' do
      it { expect(delegate.get(invalid_key.to_s)).to be nil }
    end

    describe 'with an invalid Symbol' do
      it { expect(delegate.get(invalid_key.to_sym)).to be nil }
    end
  end

  describe '#has?' do
    let(:invalid_key) { :invalid }

    define_method :call_method do |key|
      delegate.has?(key)
    end

    it 'should define the method' do
      expect(delegate)
        .to respond_to(:has?)
        .with(1).argument
        .and_keywords(:allow_undefined)
    end

    include_deferred 'should validate the key'

    describe 'with an invalid String' do
      it { expect(delegate.has?(invalid_key.to_s)).to be false }
    end

    describe 'with an invalid Symbol' do
      it { expect(delegate.has?(invalid_key.to_sym)).to be false }
    end
  end

  describe '#provider' do
    include_examples 'should define reader', :provider, nil

    context 'when initialized with a plural provider' do
      let(:value) do
        Data.define(:color, :shape).new(shape: 'octagon', color: 'red')
      end
      let(:provider) { Plumbum::ManyProvider.new(values: { shape: value }) }

      it { expect(delegate.provider).to be provider }
    end

    context 'when initialized with a singular provider' do
      let(:value) do
        Data.define(:color, :shape).new(shape: 'octagon', color: 'red')
      end
      let(:provider) { Plumbum::OneProvider.new(:sign, value:) }

      it { expect(delegate.provider).to be provider }
    end

    context 'when initialized with a default block' do
      let(:default_provider) do
        value = Data.define(:color, :shape).new(shape: 'circle', color: 'green')

        Plumbum::OneProvider.new(:sign, value:)
      end
      let(:default) { -> { default_provider } }

      it { expect(delegate.provider).to be default_provider }

      context 'when the default returns a non-provider value' do
        let(:error_message) do
          tools.assertions.error_message_for(
            :instance_of,
            as:       :provider,
            expected: Plumbum::Provider
          )
        end
        let(:default) do
          -> { Object.new.freeze }
        end

        it 'should raise an exception' do
          expect { delegate.provider }
            .to raise_error(ArgumentError, error_message)
        end
      end

      context 'when initialized with a provider' do
        let(:value) do
          Data.define(:color, :shape).new(shape: 'octagon', color: 'red')
        end
        let(:provider) { Plumbum::OneProvider.new(:sign, value:) }

        it { expect(delegate.provider).to be provider }
      end

      context 'when the default is evaluated in multiple threads' do
        let(:default) do
          lambda do
            sleep 1

            value = SecureRandom.uuid

            Plumbum::OneProvider.new(:secret, value:)
          end
        end

        it 'should ensure that the same default value is used' do
          values  = []
          threads = Array.new(3) do |index|
            Thread.new { values[index] = delegate.get(:secret) }
          end

          threads.map(&:join)

          expect(values.uniq.size).to be 1
        end
      end
    end
  end

  describe '#provider=' do
    describe 'with nil' do
      it 'should not change the provider', :aggregate_failures do
        delegate.provider = nil

        expect(delegate.provider).to be nil
        expect(delegate.provider?).to be false
      end
    end

    describe 'with an Object' do
      let(:new_value) { Object.new.freeze }
      let(:error_message) do
        tools.assertions.error_message_for(
          :instance_of,
          as:       :provider,
          expected: Plumbum::Provider
        )
      end

      it 'should raise an exception', :aggregate_failures do
        expect { delegate.provider = new_value }
          .to raise_error(ArgumentError, error_message)

        expect(delegate.provider).to be nil
        expect(delegate.provider?).to be false
      end
    end

    describe 'with a Provider' do
      let(:value) do
        Data.define(:color, :shape).new(shape: 'octagon', color: 'red')
      end
      let(:new_provider) { Plumbum::OneProvider.new(:sign, value:) }

      it 'should set the provider', :aggregate_failures do
        delegate.provider = new_provider

        expect(delegate.provider).to be new_provider
        expect(delegate.provider?).to be true
        expect(delegate.get(:sign)).to be value
      end
    end

    context 'when initialized with read_only: true' do
      let(:options) { super().merge(read_only: true) }

      describe 'with a Provider' do
        let(:value) do
          Data.define(:color, :shape).new(shape: 'octagon', color: 'red')
        end
        let(:new_provider) { Plumbum::OneProvider.new(:sign, value:) }
        let(:error_message) do
          "unable to set provider for #{delegate.class} - delegate is read_only"
        end

        it 'should raise an exception', :aggregate_failures do
          expect { delegate.provider = new_provider }
            .to raise_error Plumbum::Errors::ImmutableError, error_message

          expect(delegate.provider).to be nil
          expect(delegate.provider?).to be false
        end
      end
    end

    context 'when initialized with write_once: true' do
      let(:options) { super().merge(write_once: true) }

      describe 'with a Provider' do
        let(:value) do
          Data.define(:color, :shape).new(shape: 'octagon', color: 'red')
        end
        let(:new_provider) { Plumbum::OneProvider.new(:sign, value:) }

        it 'should set the provider', :aggregate_failures do
          delegate.provider = new_provider

          expect(delegate.provider).to be new_provider
          expect(delegate.provider?).to be true
          expect(delegate.get(:sign)).to be value
        end
      end
    end

    context 'when the delegate is frozen' do
      before(:example) { delegate.freeze }

      describe 'with a Provider' do
        let(:value) do
          Data.define(:color, :shape).new(shape: 'octagon', color: 'red')
        end
        let(:new_provider) { Plumbum::OneProvider.new(:sign, value:) }
        let(:error_message) do
          "can't modify frozen #{described_class}: #{delegate.inspect}"
        end

        it 'should raise an exception', :aggregate_failures do
          expect { delegate.provider = new_provider }
            .to raise_error(FrozenError, error_message)

          expect(delegate.provider).to be nil
          expect(delegate.provider?).to be false
        end
      end
    end

    context 'when configured with a provider' do
      let(:provider) do
        value = Data.define(:color, :shape).new(shape: 'circle', color: 'green')

        Plumbum::OneProvider.new(:sign, value:)
      end

      describe 'with nil' do
        it 'should clear the provider', :aggregate_failures do
          delegate.provider = nil

          expect(delegate.provider).to be nil
          expect(delegate.provider?).to be false
        end
      end

      describe 'with an Object' do
        let(:new_value) { Object.new.freeze }
        let(:error_message) do
          tools.assertions.error_message_for(
            :instance_of,
            as:       :provider,
            expected: Plumbum::Provider
          )
        end

        it 'should raise an exception', :aggregate_failures do
          expect { delegate.provider = new_value }
            .to raise_error(ArgumentError, error_message)

          expect(delegate.provider).to be provider
          expect(delegate.provider?).to be true
        end
      end

      describe 'with a Provider' do
        let(:value) do
          Data.define(:color, :shape).new(shape: 'octagon', color: 'red')
        end
        let(:new_provider) { Plumbum::OneProvider.new(:sign, value:) }

        it 'should set the provider', :aggregate_failures do
          delegate.provider = new_provider

          expect(delegate.provider).to be new_provider
          expect(delegate.provider?).to be true
          expect(delegate.get(:sign)).to be value
        end
      end

      context 'when initialized with read_only: true' do
        let(:options) { super().merge(read_only: true) }

        describe 'with nil' do
          let(:error_message) do
            "unable to set provider for #{delegate.class} - delegate is " \
              'read_only'
          end

          it 'should raise an exception', :aggregate_failures do
            expect { delegate.provider = nil }
              .to raise_error Plumbum::Errors::ImmutableError, error_message

            expect(delegate.provider).to be provider
            expect(delegate.provider?).to be true
          end
        end

        describe 'with a Provider' do
          let(:value) do
            Data.define(:color, :shape).new(shape: 'octagon', color: 'red')
          end
          let(:new_provider) { Plumbum::OneProvider.new(:sign, value:) }
          let(:error_message) do
            "unable to set provider for #{delegate.class} - delegate is " \
              'read_only'
          end

          it 'should raise an exception', :aggregate_failures do
            expect { delegate.provider = new_provider }
              .to raise_error Plumbum::Errors::ImmutableError, error_message

            expect(delegate.provider).to be provider
            expect(delegate.provider?).to be true
          end
        end
      end

      context 'when initialized with write_once: true' do
        let(:options) { super().merge(write_once: true) }

        describe 'with nil' do
          let(:error_message) do
            "unable to set provider for #{delegate.class} - delegate already " \
              'has a provider'
          end

          it 'should raise an exception', :aggregate_failures do
            expect { delegate.provider = nil }
              .to raise_error Plumbum::Errors::ImmutableError, error_message

            expect(delegate.provider).to be provider
            expect(delegate.provider?).to be true
          end
        end

        describe 'with a Provider' do
          let(:value) do
            Data.define(:color, :shape).new(shape: 'octagon', color: 'red')
          end
          let(:new_provider) { Plumbum::OneProvider.new(:sign, value:) }
          let(:error_message) do
            "unable to set provider for #{delegate.class} - delegate already " \
              'has a provider'
          end

          it 'should raise an exception', :aggregate_failures do
            expect { delegate.provider = new_provider }
              .to raise_error Plumbum::Errors::ImmutableError, error_message

            expect(delegate.provider).to be provider
            expect(delegate.provider?).to be true
          end
        end
      end

      context 'when the delegate is frozen' do
        before(:example) { delegate.freeze }

        describe 'with a Provider' do
          let(:value) do
            Data.define(:color, :shape).new(shape: 'octagon', color: 'red')
          end
          let(:new_provider) { Plumbum::OneProvider.new(:sign, value:) }
          let(:error_message) do
            "can't modify frozen #{described_class}: #{delegate.inspect}"
          end

          it 'should raise an exception', :aggregate_failures do
            expect { delegate.provider = new_provider }
              .to raise_error(FrozenError, error_message)

            expect(delegate.provider).to be provider
            expect(delegate.provider?).to be true
          end
        end
      end
    end
  end

  describe '#provider?' do
    include_examples 'should define predicate', :provider?, false

    context 'when initialized with a provider' do
      let(:value) do
        Data.define(:color, :shape).new(shape: 'octagon', color: 'red')
      end
      let(:provider) { Plumbum::OneProvider.new(:sign, value:) }

      it { expect(delegate.provider?).to be true }
    end

    context 'when initialized with a default block' do
      let(:default_provider) do
        value = Data.define(:color, :shape).new(shape: 'circle', color: 'green')

        Plumbum::OneProvider.new(:sign, value:)
      end
      let(:default) do
        -> { default_provider }
      end

      it { expect(delegate.provider?).to be false }

      context 'when the default is evaluated' do
        before(:example) { delegate.has?(:sign) }

        it { expect(delegate.provider?).to be true }
      end
    end
  end

  describe '#read_only?' do
    include_examples 'should define predicate', :read_only?

    it { expect(delegate.read_only?).to be false }

    context 'when initialized with read_only: false' do
      let(:options) { super().merge(read_only: false) }

      it { expect(delegate.read_only?).to be false }
    end

    context 'when initialized with read_only: true' do
      let(:options) { super().merge(read_only: true) }

      it { expect(delegate.read_only?).to be true }
    end
  end

  describe '#set' do
    let(:invalid_key)   { :invalid }
    let(:changed_value) { Object.new.freeze }

    define_method :call_method do |key|
      subject.set(key, Object.new.freeze)
    end

    it { expect(delegate).to respond_to(:set).with(2).arguments }

    include_deferred 'should validate the key'

    describe 'with an invalid String', :aggregate_failures do
      let(:error_message) do
        "invalid key #{invalid_key.to_s.inspect} for #{delegate.class}"
      end

      it 'should raise an exception' do
        expect { delegate.set(invalid_key.to_s, changed_value) }
          .to raise_error Plumbum::Errors::InvalidKeyError, error_message
      end
    end

    describe 'with an invalid Symbol', :aggregate_failures do
      let(:error_message) do
        "invalid key #{invalid_key.to_s.inspect} for #{delegate.class}"
      end

      it 'should raise an exception' do
        expect { delegate.set(invalid_key.to_sym, changed_value) }
          .to raise_error Plumbum::Errors::InvalidKeyError, error_message
      end
    end
  end

  describe '#write_once?' do
    include_examples 'should define predicate', :write_once?

    it { expect(delegate.write_once?).to be false }

    context 'when initialized with write_once: false' do
      let(:options) { super().merge(write_once: false) }

      it { expect(delegate.write_once?).to be false }
    end

    context 'when initialized with write_once: true' do
      let(:options) { super().merge(write_once: true) }

      it { expect(delegate.write_once?).to be true }
    end
  end
end
