# frozen_string_literal: true

require 'plumbum/dependencies'

RSpec.describe Plumbum::Dependencies do
  describe '.default_provider' do
    let(:provider) { described_class.default_provider }

    include_examples 'should define class reader',
      :default_provider,
      -> { be_a Plumbum::ManyProvider }

    it 'should memoize the value' do
      expect(provider).to be described_class.default_provider
    end

    it 'should provide a Clock dependency' do
      expect(provider.get(:clock)).to be_a described_class::Clock
    end

    it 'should provide a FileSystem dependency' do
      expect(provider.get(:file_system)).to be_a described_class::FileSystem
    end

    it 'should provide a ShellCommand dependency' do
      expect(provider.get(:shell_command))
        .to be_a described_class::ShellCommand
    end

    it 'should provide a StandardIo dependency' do
      expect(provider.get(:standard_io)).to be_a described_class::StandardIo
    end

    context 'when the provider is evaluated in multiple threads' do
      around(:example) do |example|
        previous = described_class.instance_variable_get(:@default_provider)

        described_class.remove_instance_variable(:@default_provider) if previous

        example.call
      ensure
        described_class.instance_variable_set(:@default_provider, previous)
      end

      before(:example) do
        allow(Plumbum::ManyProvider)
          .to receive(:new)
          .and_wrap_original do |original, **kwargs|
            sleep 1

            original.call(**kwargs)
          end
      end

      it 'should ensure that the same provider value is used' do
        values  = []
        threads = Array.new(3) do |index|
          Thread.new do
            values[index] = described_class.default_provider
          end
        end

        threads.map(&:join)

        expect(values.uniq.size).to be 1
      end
    end
  end

  describe '.provider' do
    let(:provider) { described_class.provider }

    include_examples 'should define class reader',
      :provider,
      -> { be_a Plumbum::Providers::Delegate }

    it 'should memoize the value' do
      expect(provider).to be described_class.provider
    end

    it 'should wrap a standard dependency provider' do
      expect(provider.provider).to be described_class.default_provider
    end

    it 'should provide a Clock dependency' do
      expect(provider.get(:clock)).to be_a described_class::Clock
    end

    it 'should provide a FileSystem dependency' do
      expect(provider.get(:file_system)).to be_a described_class::FileSystem
    end

    it 'should provide a ShellCommand dependency' do
      expect(provider.get(:shell_command))
        .to be_a described_class::ShellCommand
    end

    it 'should provide a StandardIo dependency' do
      expect(provider.get(:standard_io)).to be_a described_class::StandardIo
    end

    context 'when the provider is evaluated in multiple threads' do
      around(:example) do |example|
        previous = described_class.instance_variable_get(:@provider)

        described_class.remove_instance_variable(:@provider) if previous

        example.call
      ensure
        described_class.instance_variable_set(:@provider, previous)
      end

      before(:example) do
        allow(Plumbum::Providers::Delegate)
          .to receive(:new)
          .and_wrap_original do |original, **kwargs|
            sleep 1

            original.call(**kwargs)
          end
      end

      it 'should ensure that the same provider value is used' do
        values  = []
        threads = Array.new(3) do |index|
          Thread.new do
            values[index] = described_class.provider
          end
        end

        threads.map(&:join)

        expect(values.uniq.size).to be 1
      end
    end

    context 'when configured with an alternate provider' do
      let(:custom_provider) do
        Plumbum::ManyProvider.new(
          values: {
            clock:         instance_double(Plumbum::Dependencies::Clock),
            file_system:   instance_double(Plumbum::Dependencies::FileSystem),
            shell_command: instance_double(Plumbum::Dependencies::ShellCommand),
            standard_io:   instance_double(Plumbum::Dependencies::StandardIo)
          }
        )
      end

      around(:example) do |example|
        previous = described_class.instance_variable_get(:@provider)

        described_class.remove_instance_variable(:@provider) if previous

        example.call
      ensure
        described_class.instance_variable_set(:@provider, previous)
      end

      it 'should set the provider' do
        described_class.provider.provider = custom_provider

        expect(described_class.provider.get(:clock))
          .to be custom_provider.get(:clock)
      end
    end
  end
end
