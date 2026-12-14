# frozen_string_literal: true

require 'plumbum/scoped/one_provider'
require 'plumbum/rspec/deferred/provider_examples'

RSpec.describe Plumbum::Scoped::OneProvider do
  include Plumbum::RSpec::Deferred::ProviderExamples

  subject(:provider) { described_class.new(key) }

  let(:key)         { 'session' }
  let(:valid_pairs) { {} }

  describe '.new' do
    it 'should define the constructor' do
      expect(described_class)
        .to be_constructible
        .with(1).argument
    end

    wrap_deferred 'should validate the key' do # rubocop:disable RSpec/EmptyExampleGroup
      define_method :call_method do |key|
        described_class.new(key)
      end
    end
  end

  include_deferred 'should implement the Provider interface',
    default_accessors: false,
    has_options:       false

  describe '#get' do
    describe 'with an invalid String' do
      let(:key) { 'secret' }
      let(:error_message) do
        "unable to read value for key #{key.to_s.inspect} - not in scoped block"
      end

      it 'should raise an exception' do
        expect { provider.get(key.to_s) }.to raise_error(
          Plumbum::Errors::ScopeNotInitializedError,
          error_message
        )
      end
    end

    describe 'with an invalid Symbol' do
      let(:key) { 'secret' }
      let(:error_message) do
        "unable to read value for key #{key.to_s.inspect} - not in scoped block"
      end

      it 'should raise an exception' do
        expect { provider.get(key.to_sym) }.to raise_error(
          Plumbum::Errors::ScopeNotInitializedError,
          error_message
        )
      end
    end

    describe 'with a valid String' do
      let(:error_message) do
        "unable to read value for key #{key.to_s.inspect} - not in scoped block"
      end

      it 'should raise an exception' do
        expect { provider.get(key.to_s) }.to raise_error(
          Plumbum::Errors::ScopeNotInitializedError,
          error_message
        )
      end
    end

    describe 'with a valid Symbol' do
      let(:error_message) do
        "unable to read value for key #{key.to_s.inspect} - not in scoped block"
      end

      it 'should raise an exception' do
        expect { provider.get(key.to_sym) }.to raise_error(
          Plumbum::Errors::ScopeNotInitializedError,
          error_message
        )
      end
    end

    context 'when evaluating a scoped value block' do
      let(:scoped_value) { Data.define(:username).new(username: 'Kevin Flynn') }

      it 'should return the scoped value' do
        provider.with_value(scoped_value) do
          expect(provider.get(key)).to be scoped_value
        end
      end

      context 'when the scoped value is nil' do
        let(:scoped_value) { nil }

        it 'should return the scoped value' do
          provider.with_value(scoped_value) do
            expect(provider.get(key)).to be scoped_value
          end
        end
      end
    end
  end

  describe '#has?' do
    it { expect(provider.has?(key)).to be false }

    context 'when evaluating a scoped value block' do
      let(:scoped_value) { Data.define(:username).new(username: 'Kevin Flynn') }

      it 'should return true' do
        provider.with_value(scoped_value) do
          expect(provider.has?(key)).to be true
        end
      end

      context 'when the scoped value is nil' do
        let(:scoped_value) { nil }

        it 'should return true' do
          provider.with_value(scoped_value) do
            expect(provider.has?(key)).to be true
          end
        end
      end
    end
  end

  describe '#key' do
    include_examples 'should define reader', :key, -> { key }
  end

  describe '#read_only?' do
    it { expect(provider.read_only?).to be true }
  end

  describe '#set' do
    let(:changed_value) { Object.new.freeze }

    describe 'with an valid String' do
      let(:error_message) do
        "unable to change immutable value for #{provider.class} with key " \
          "#{key.to_s.inspect}"
      end

      it 'should raise an exception' do
        expect { provider.set(key.to_s, changed_value) }
          .to raise_error Plumbum::Errors::ImmutableError, error_message
      end
    end

    describe 'with an valid Symbol' do
      let(:error_message) do
        "unable to change immutable value for #{provider.class} with key " \
          "#{key.to_s.inspect}"
      end

      it 'should raise an exception' do
        expect { provider.set(key.to_sym, changed_value) }
          .to raise_error Plumbum::Errors::ImmutableError, error_message
      end
    end

    context 'when evaluating a scoped value block' do
      let(:scoped_value) { Data.define(:username).new(username: 'Kevin Flynn') }
      let(:error_message) do
        "unable to change immutable value for #{provider.class} with key " \
          "#{key.to_s.inspect}"
      end

      it 'should raise an exception' do
        provider.with_value(scoped_value) do
          expect { provider.set(key.to_s, changed_value) }
            .to raise_error Plumbum::Errors::ImmutableError, error_message
        end
      end
    end
  end

  describe '#value' do
    let(:error_message) do
      "unable to read value for key #{key.inspect} - not in scoped block"
    end

    it 'should raise an exception' do
      expect { provider.value }.to raise_error(
        Plumbum::Errors::ScopeNotInitializedError,
        error_message
      )
    end

    context 'when evaluating a scoped value block' do
      let(:scoped_value) { Data.define(:username).new(username: 'Kevin Flynn') }

      it 'should return the scoped value' do
        provider.with_value(scoped_value) do
          expect(provider.value).to be scoped_value
        end
      end
    end
  end

  describe '#with_value' do
    let(:error_message) do
      "unable to read value for key #{key.to_s.inspect} - not in scoped block"
    end
    let(:session) { Data.define(:username).new(username: 'Alan Bradley') }

    it 'should define the method' do
      expect(provider)
        .to respond_to(:with_value)
        .with(1).argument
        .and_a_block
    end

    it 'should call the block' do
      expect { |block| provider.with_value(session, &block) }.to yield_control
    end

    it 'should return the value returned by the block' do
      expect(provider.with_value(session) { :ok }).to be :ok
    end

    it 'should set the provider value within the block' do
      captured = nil

      provider.with_value(session) { captured = provider.value }

      expect(captured).to be session
    end

    it 'should clear the provider value outside the block' do
      provider.with_value(session) { nil }

      expect { provider.value }.to raise_error(
        Plumbum::Errors::ScopeNotInitializedError,
        error_message
      )
    end

    it 'should pass the value to created Fibers' do
      captured = nil

      provider.with_value(session) do
        captured = Fiber.new { provider.value }.resume
      end

      expect(captured).to be session
    end

    it 'should pass the value to created Threads' do
      captured = nil

      provider.with_value(session) do
        Thread.new { captured = provider.value }.join
      end

      expect(captured).to be session
    end

    # rubocop:disable-next RSpec/ExampleLength
    it 'should set independent values for sibling Fibers' do
      captured = []
      users    = ['Alan Bradley', 'Ed Dillinger', 'Kevin Flynn']
      fibers   = users.map do |username|
        Fiber.new do
          provider.with_value(username) do
            Fiber.yield

            captured << provider.value
          end
        end
      end

      2.times { fibers.map(&:resume) }

      expect(captured).to eq(users)
    end

    # rubocop:disable-next RSpec/ExampleLength
    it 'should set independent values for sibling Threads' do
      captured = []
      users    = ['Alan Bradley', 'Ed Dillinger', 'Kevin Flynn']

      users
        .map do |username|
          Thread.new do
            provider.with_value(username) do
              sleep 1

              captured << provider.value
            end
          end
        end
        .map(&:join)

      expect(captured).to match_array(users)
    end

    context 'when evaluating a scoped value block' do
      let(:scoped_value) { Data.define(:username).new(username: 'Kevin Flynn') }
      let(:error_message) do
        "unable to write value #{session.inspect} for key " \
          "#{key.to_s.inspect} - key already exists with value " \
          "#{scoped_value.inspect}"
      end

      it 'should return the scoped value' do
        provider.with_value(scoped_value) do
          expect { provider.with_value(session) { nil } }
            .to raise_error(
              Plumbum::Errors::ScopeAlreadyInitializedError,
              error_message
            )
        end
      end
    end

    context 'when the block raises an exception' do
      let(:block) { -> { raise 'Something went wrong.' } }

      it 'should raise an exception' do
        expect { provider.with_value(session, &block) }
          .to raise_error(RuntimeError, 'Something went wrong.')
      end

      it 'should clear the provider value outside the block' do
        begin
          provider.with_value(session, &block)
        rescue RuntimeError
          # Do nothing
        end

        expect { provider.value }.to raise_error(
          Plumbum::Errors::ScopeNotInitializedError,
          error_message
        )
      end
    end

    context 'when the block throws a value' do
      let(:block) { -> { throw :signal } }

      it 'should throw the value' do
        expect { provider.with_value(session, &block) }.to throw_symbol(:signal)
      end

      it 'should clear the provider value outside the block' do
        catch(:signal) { provider.with_value(session, &block) }

        expect { provider.value }.to raise_error(
          Plumbum::Errors::ScopeNotInitializedError,
          error_message
        )
      end
    end
  end

  describe '#write_once?' do
    it { expect(provider.write_once?).to be false }
  end
end
