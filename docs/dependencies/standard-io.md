---
breadcrumbs:
  - name: Documentation
    path: '/'
  - name: Dependencies
    path: '/dependencies'
---

# StandardIo Dependency

The [StandardIo](./standard-io) dependency wraps the standard input, output, and error streams.

```ruby
standard_io = Plumbum::Dependencies::StandardIo.new

standard_io.write_output('Enter your name:')
standard_io.write_output('> ', newline: false)

name = standard_io.read_input.strip

if name.empty?
  standard_io.write_error('Please enter a valid name.')
end
```

A `StandardIo` dependency can be initialized with custom input and output streams, which must be instances of class `IO` (including `File` objects and `StringIO` instances). You can also pass a `Proc` that returns an `IO` instance when called; lazy streams will only be evaluated when the stream is read from or written to for the first time.

```ruby
error_stream  = StringIO.new
input_stream  = StringIO.new
output_stream = StringIO.new

standard_io = Plumbum::Dependencies::StandardIo.new(
  error_stream:,
  input_stream:,
  output_stream: -> { output_stream }
)
```

For a full list of methods defined by the `StandardIo` dependency, see the [Reference docs](../reference/plumbum/dependencies/standard-io).

## Contents

- [StandardIo Methods](#standardio-methods)
  - [#read_input](#read_input)
  - [#write_error](#write_error)
  - [#write_output](#write_output)
- [StandardIo Mocks](#standardio-mocks)

## StandardIo Methods

The `StandardIo` dependency defines the following methods:

### `#read_input`

The `#read_input` method reads the next line from the input stream.

```ruby
line = standard_io.read_input
line.class
#=> String
line.end_with?("\n")
#=> true
```

[Back to Top](#)

### `#write_error`

The `#write_error` method writes the given string to the error stream.

```ruby
standard_io.write_error('Please enter a valid name.')
```

The `#write_error` method accepts the following options:

`:newline`
: If true and the given string does not end in a newline, automatically appends a newline to the string. Defaults to `true`.

[Back to Top](#)

### `#write_output`

The `#write_output` method writes the given string to the output stream.

```ruby
standard_io.write_output('Enter your name:')
standard_io.write_output('> ', newline: false)
```

The `#write_output` method accepts the following options:

`:newline`
: If true and the given string does not end in a newline, automatically appends a newline to the string. Defaults to `true`.

[Back to Top](#)

## StandardIo Mocks

A `StandardIo::Mock` instance uses `StringIO` objects to represent the input, error, and output streams.

```ruby
mock = Plumbum::Dependencies::FileSystem::StandardIo.new
mock.write_output('Greetings, starfighter!')

mock.output_stream.class
#=> StringIO
mock.output_stream.string
#=> "Greetings, starfighter!\n"
```

You can access the input, error, and output streams using the `#input_stream`, `#error_stream`, and `#output_stream` methods, respectively. Additionally, you can read the `#combined_stream` method to see all of the combined error and output text.

The `StandardIo::Mock` instance also defines a helper method for setting up an input stream to be read.

```ruby
mock.append_for_read("Jane Doe\n", "John Doe\n")

input = mock.read_input
input
#=> "Jane Doe\n"

input = mock.read_input
input
#=> "John Doe\n"
```

[Back to Top](#)
