# frozen_string_literal: true

require 'plumbum/dependencies/standard_io/mock'

RSpec.describe Plumbum::Dependencies::StandardIo::Mock do
  subject(:mock_io) { described_class.new(**constructor_options) }

  let(:constructor_options) { {} }

  describe '#append_for_read' do
    let(:message) { 'Greetings, starfighter!' }

    it 'should define the method' do
      expect(mock_io)
        .to respond_to(:append_for_read)
        .with(1).argument
        .and_unlimited_arguments
    end

    it { expect(mock_io.append_for_read(message)).to be mock_io }

    it 'should append the string to the input stream', :aggregate_failures do
      expect { mock_io.append_for_read(message) }.to(
        change { mock_io.input_stream.string.length }.by(message.length + 1)
      )

      expect(mock_io.input_stream.string).to end_with("#{message}\n")
    end

    describe 'with a message ending in a newline' do
      let(:message) { "Greetings, starfighter!\n" }

      it 'should append the string to the input stream', :aggregate_failures do
        expect { mock_io.append_for_read(message) }.to(
          change { mock_io.input_stream.string.length }.by(message.length)
        )

        expect(mock_io.input_stream.string).to end_with(message)
      end
    end

    describe 'with a multi-line message' do
      let(:message) do
        <<~MESSAGE.strip
          Greetings, starfighters!

          You have been recruited by the Star League to defend the frontier
          against Xur and the Ko-Dan Armada!
        MESSAGE
      end

      it 'should append the string to the stream', :aggregate_failures do
        expect { mock_io.append_for_read(message) }.to(
          change { mock_io.input_stream.string.length }.by(message.length + 1)
        )

        expect(mock_io.input_stream.string).to end_with("#{message}\n")
      end
    end

    describe 'with multiple messages' do
      let(:messages) do
        [
          'Greetings, starfighters!',
          "\n",
          'You have been recruited by the Star League to defend the frontier ' \
          'against Xur and the Ko-Dan Armada!'
        ]
      end
      let(:expected) do
        messages
          .map { |str| str.end_with?("\n") ? str : "#{str}\n" }
          .join
      end

      it 'should append the strings to the input stream', :aggregate_failures do
        expect { mock_io.append_for_read(*messages) }.to(
          change { mock_io.input_stream.string.length }.by(expected.length)
        )

        expect(mock_io.input_stream.string).to end_with(expected)
      end
    end
  end

  describe '#combined_stream' do
    include_examples 'should define reader',
      :combined_stream,
      -> { be_a(StringIO).and(satisfy { |io| io.string.empty? }) }

    context 'when input data is requested' do
      let(:expected) do
        "Enter Your Name:\n> "
      end

      before(:example) do
        mock_io.write_output('Enter Your Name:')
        mock_io.write_output('> ', newline: false)
        mock_io.read_input
      end

      it { expect(mock_io.combined_stream.string).to be == expected }

      context 'when the input stream has unread data' do
        let(:input_stream)        { StringIO.new("Alex Rogan\n") }
        let(:constructor_options) { super().merge(input_stream:) }
        let(:expected) do
          "Enter Your Name:\n> Alex Rogan\n"
        end

        it { expect(mock_io.combined_stream.string).to be == expected }
      end
    end

    context 'when output data is written' do
      let(:message) do
        <<~MESSAGE.strip
          Greetings, starfighters!

          You have been recruited by the Star League to defend the frontier
          against Xur and the Ko-Dan Armada!
        MESSAGE
      end
      let(:expected) { "#{message}\n" }

      before(:example) { mock_io.write_output(message) }

      it { expect(mock_io.combined_stream.string).to be == expected }
    end

    context 'when error data is written' do
      let(:warning) do
        '[WARNING] Death Blossom is a weapon of last resort.'
      end
      let(:expected) { "#{warning}\n" }

      before(:example) { mock_io.write_error(warning) }

      it { expect(mock_io.combined_stream.string).to be == expected }
    end

    context 'when there are multiple IO events' do
      let(:input_stream)        { StringIO.new("Alex Rogan\n") }
      let(:constructor_options) { super().merge(input_stream:) }
      let(:message) do
        <<~MESSAGE.strip
          Greetings, starfighters!

          You have been recruited by the Star League to defend the frontier
          against Xur and the Ko-Dan Armada!
        MESSAGE
      end
      let(:warning) do
        '[WARNING] Death Blossom is a weapon of last resort.'
      end
      let(:expected) do
        <<~EXPECTED
          Enter Your Name:
          > Alex Rogan

          Greetings, starfighters!

          You have been recruited by the Star League to defend the frontier
          against Xur and the Ko-Dan Armada!

          [WARNING] Death Blossom is a weapon of last resort.
        EXPECTED
      end

      before(:example) do
        mock_io.write_output('Enter Your Name:')
        mock_io.write_output('> ', newline: false)
        mock_io.read_input

        mock_io.write_output
        mock_io.write_output(message)
        mock_io.write_output

        mock_io.write_error(warning)
      end

      it 'should combine the input and output streams' do
        # Danger: Crossing streams may result in total protonic reversal.
        expect(mock_io.combined_stream.string).to be == expected
      end
    end
  end

  describe '#error_stream' do
    include_examples 'should define reader',
      :error_stream,
      -> { be_a(StringIO).and(satisfy { |io| io.string.empty? }) }

    context 'when initialized with error_stream: value' do
      let(:error_stream)        { StringIO.new }
      let(:constructor_options) { super().merge(error_stream:) }

      it { expect(mock_io.error_stream).to be error_stream }
    end
  end

  describe '#input_stream' do
    include_examples 'should define reader',
      :input_stream,
      -> { be_a(StringIO).and(satisfy { |io| io.string.empty? }) }

    context 'when initialized with input_stream: value' do
      let(:input_stream)        { StringIO.new }
      let(:constructor_options) { super().merge(input_stream:) }

      it { expect(mock_io.input_stream).to be input_stream }
    end
  end

  describe '#output_stream' do
    include_examples 'should define reader',
      :output_stream,
      -> { be_a(StringIO).and(satisfy { |io| io.string.empty? }) }

    context 'when initialized with output_stream: value' do
      let(:output_stream)       { StringIO.new }
      let(:constructor_options) { super().merge(output_stream:) }

      it { expect(mock_io.output_stream).to be output_stream }
    end
  end

  describe '#read_input' do
    it { expect(mock_io).to respond_to(:read_input).with(0).arguments }

    it { expect(mock_io.read_input).to be nil }

    it 'should not update the combined stream' do
      expect { mock_io.read_input }
        .not_to change(mock_io.combined_stream, :string)
    end

    context 'when the input stream has unread data' do
      let(:raw_input) { "Greetings, programs!\n" }

      before(:example) do
        mock_io.append_for_read(raw_input)
      end

      it { expect(mock_io.read_input).to be == raw_input }

      it 'should append the input to the combined stream' do
        expect { mock_io.read_input }
          .to change(mock_io.combined_stream, :string)
          .to(satisfy { |str| str.end_with?(raw_input) })
      end
    end
  end

  describe '#write_error' do
    it 'should define the method' do
      expect(mock_io)
        .to respond_to(:write_error)
        .with(0..1).arguments
        .and_keywords(:newline)
    end

    describe 'with no parameters' do
      it { expect { mock_io.write_error }.not_to output.to_stderr }

      it 'should write a newline to the error stream' do
        mock_io.write_error

        expect(mock_io.error_stream.string).to be == "\n"
      end
    end

    describe 'with no message and newline: false' do
      it 'should not write to the error stream' do
        mock_io.write_error(newline: false)

        expect(mock_io.error_stream.string).to be == ''
      end
    end

    describe 'with no message and newline: true' do
      it 'should write a newline to the error stream' do
        mock_io.write_error(newline: true)

        expect(mock_io.error_stream.string).to be == "\n"
      end
    end

    describe 'with an empty String' do
      let(:message) { '' }

      it { expect { mock_io.write_error }.not_to output.to_stderr }

      it 'should write a newline to the error stream' do
        mock_io.write_error('')

        expect(mock_io.error_stream.string).to be == "\n"
      end

      describe 'with newline: false' do
        it 'should not write to the error stream' do
          mock_io.write_error('', newline: false)

          expect(mock_io.error_stream.string).to be == ''
        end
      end

      describe 'with newline: true' do
        it 'should write a newline to the error stream' do
          mock_io.write_error('', newline: true)

          expect(mock_io.error_stream.string).to be == "\n"
        end
      end
    end

    describe 'with a non-empty String' do
      let(:message) { 'Greetings, programs!' }

      it 'should write the message to the error stream with a newline' do
        mock_io.write_error(message)

        expect(mock_io.error_stream.string).to be == "#{message}\n"
      end

      it 'should append the output to the combined stream' do
        expect { mock_io.write_error(message) }
          .to change(mock_io.combined_stream, :string)
          .to(satisfy { |str| str.end_with?("#{message}\n") })
      end

      describe 'with newline: false' do
        it 'should write the message to the error stream' do
          mock_io.write_error(message, newline: false)

          expect(mock_io.error_stream.string).to be == message
        end

        it 'should append the output to the combined stream' do
          expect { mock_io.write_error(message, newline: false) }
            .to change(mock_io.combined_stream, :string)
            .to(satisfy { |str| str.end_with?(message) })
        end
      end

      describe 'with newline: true' do
        it 'should write the message to the error stream with a newline' do
          mock_io.write_error(message)

          expect(mock_io.error_stream.string).to be == "#{message}\n"
        end

        it 'should append the output to the combined stream' do
          expect { mock_io.write_error(message, newline: true) }
            .to change(mock_io.combined_stream, :string)
            .to(satisfy { |str| str.end_with?("#{message}\n") })
        end
      end
    end
  end

  describe '#write_output' do
    it 'should define the method' do
      expect(mock_io)
        .to respond_to(:write_output)
        .with(0..1).arguments
        .and_keywords(:newline)
    end

    describe 'with no parameters' do
      it { expect { mock_io.write_output }.not_to output.to_stdout }

      it 'should write a newline to the error stream' do
        mock_io.write_output

        expect(mock_io.output_stream.string).to be == "\n"
      end
    end

    describe 'with no message and newline: false' do
      it 'should not write to the error stream' do
        mock_io.write_output(newline: false)

        expect(mock_io.output_stream.string).to be == ''
      end
    end

    describe 'with no message and newline: true' do
      it 'should write a newline to the error stream' do
        mock_io.write_output(newline: true)

        expect(mock_io.output_stream.string).to be == "\n"
      end
    end

    describe 'with an empty String' do
      let(:message) { '' }

      it { expect { mock_io.write_output }.not_to output.to_stdout }

      it 'should write a newline to the error stream' do
        mock_io.write_output('')

        expect(mock_io.output_stream.string).to be == "\n"
      end

      describe 'with newline: false' do
        it 'should not write to the error stream' do
          mock_io.write_output('', newline: false)

          expect(mock_io.output_stream.string).to be == ''
        end
      end

      describe 'with newline: true' do
        it 'should write a newline to the error stream' do
          mock_io.write_output('', newline: true)

          expect(mock_io.output_stream.string).to be == "\n"
        end
      end
    end

    describe 'with a non-empty String' do
      let(:message) { 'Greetings, programs!' }

      it 'should write the message to the error stream with a newline' do
        mock_io.write_output(message)

        expect(mock_io.output_stream.string).to be == "#{message}\n"
      end

      it 'should append the output to the combined stream' do
        expect { mock_io.write_output(message) }
          .to change(mock_io.combined_stream, :string)
          .to(satisfy { |str| str.end_with?("#{message}\n") })
      end

      describe 'with newline: false' do
        it 'should write the message to the error stream' do
          mock_io.write_output(message, newline: false)

          expect(mock_io.output_stream.string).to be == message
        end

        it 'should append the output to the combined stream' do
          expect { mock_io.write_output(message, newline: false) }
            .to change(mock_io.combined_stream, :string)
            .to(satisfy { |str| str.end_with?(message) })
        end
      end

      describe 'with newline: true' do
        it 'should write the message to the error stream with a newline' do
          mock_io.write_output(message)

          expect(mock_io.output_stream.string).to be == "#{message}\n"
        end

        it 'should append the output to the combined stream' do
          expect { mock_io.write_output(message, newline: true) }
            .to change(mock_io.combined_stream, :string)
            .to(satisfy { |str| str.end_with?("#{message}\n") })
        end
      end
    end
  end
end
