---
breadcrumbs:
  - name: Documentation
    path: '/'
  - name: Dependencies
    path: '/dependencies'
---

# ShellCommand Dependency

The [ShellCommand](./file-system) dependency runs shell commands and captures their output.

```ruby
shell_command = Plumbum::Dependencies::ShellCommand.new

# Run A Shell Command And Capture Output
result = shell_command.capture('bundler-audit')
# Runs the `bundler-audit` command and captures the STDERR and STDOUT
# output streams.

result.class
#=> Cuprum::Result
result.success?
#=> true

result.value.class
#=> Plumbum::Dependencies::ShellCommand::CapturedOutput
result.value.status.exitstatus
#=> 0  The status code returned by the command.
result.value.error
#=> The captured STDERR output.
result.value.output
#=> The captured STDOUT output.
```

Internally, the `ShellCommand` dependency passes the command to native Ruby methods such as `Kernel.spawn` and `Open3.popen3`.

For a full list of methods defined by the `ShellCommand` dependency, see the [Reference docs](../reference/plumbum/dependencies/shell-command).

## Contents

- [Arguments, Options, And Environment](#arguments-options-and-environment)
- [ShellCommand Methods](#shellcommand-methods)
  - [#capture](#capture)
  - [#spawn](#spawn)
- [ShellCommand Mocks](#shellcommand-mocks)

## Arguments, Options, And Environment

For commands that require arguments or custom environment flags, the `ShellCommand` dependency can generate the correct shell command string from Ruby options. Both the [#capture](#capture) and [#spawn](#spawn) methods support generating commands.

To generate the command, pass in the base shell command (such as `bundler-audit`) as well as one or more of the following keywords:

`:arguments`
: An `Array` used for passing positional arguments, such as file or directory paths. Any argument values will be joined with spaces and appended to the command before any options.

`:options`
: A `Hash` used for passing flags and optional values. Any options will be converted to shell flags or values and appended to the command after any arguments.

For example, if we call the following command:

```
arguments   = ['./install']
options     = { q: true, format: :json }
environment = { bundler_gemfile: 'gemfiles/extras.gemfile' }

spawn('bundler-audit', arguments:, options:, environment:`
```

Then `ShellCommand` will generate and execute the following shell command:

```bash
BUNDLE_GEMFILE=gemfiles/extras.gemfile bundler-audit ./install -q --format=json
```

If you need finer control over how options are generated, you can always pass the full command string to `ShellCommand` directly.

[Back to Top](#)

## ShellCommand Methods

The `ShellCommand` dependency defines the following methods:

### `#capture`

The `#capture` method executes the shell command and returns the captured output.

```ruby
result = shell_command.capture(%(ruby -e "puts 'OK!'"))
result.class
#=> Cuprum::Result
result.success?
#=> true
result.value.class
#=> Plumbum::Dependencies::ShellCommand::CapturedOutput
result.value.status.exitstatus
#=> 0
result.value.output
#=> "OK!\n"
result.value.error
#=> ""
```

Calling `#capture` will invoke the shell command and return a <a href="https://www.sleepingkingstudios.com/cuprum/results" target="_blank">Cuprum::Result</a>.

If the command returned with a status of `0`, the result will have `#success?` as `true`. If the command returned a non-zero status, the result will have a `#success` as `false`, and the `result.error` will be an instance of `Plumbum::Errors::ShellCommandFailure`.

Either way, the result `#value` will be a `Data` object with keys `#status`, `#output`, and `#error`:

- The `value.status` method will return the `Process::Status` object returned by calling the command. To retrieve the status value as an integer, call `value.status.exitstatus`.
- The `value.output` method will return the captured output from the `STDOUT` stream.
- The `value.error` method will return the captured output from the `STDERR` stream.

[Back to Top](#)

### `#spawn`

The `#spawn` method spawns a process to run the shell command.

```ruby
arguments   = ['./install']
options     = { q: true, format: :json }
environment = { bundler_gemfile: 'gemfiles/extras.gemfile' }
result      =
  shell_command.capture('bundler-audit', arguments:, environment:, options:)
result.class
#=> Cuprum::Result
result.success?
#=> true
```

Unlike [#capture](#capture), the `#spawn` method does not intercept the input, output, or error streams, so a process invoked using `#spawn` will output to the terminal as normal.

If the command returned with a status of `0`, the result will have `#success?` as `true`. If the command returned a non-zero status, the result will have a `#success` as `false`, and the `result.error` will be an instance of `Plumbum::Errors::ShellCommandFailure`.

Either way, the result `#value` will be `nil`.

[Back to Top](#)

## ShellCommand Mocks

A `ShellCommand::Mock` instance emulates running shell commands and tracks command invocations.

```ruby
mock = Plumbum::Dependencies::ShellCommand::Mock.new

mock.capture('somecommand', arguments: ['.'], options: { unsafe: true })
#=> Does not run the unsafe command.

mock.recorded_commands
#=> ["somecommand . --unsafe"]
```

The `ShellCommand::Mock` keeps track of invoked commands using the `#recorded_commands` helper, allowing you to write tests that assert what shell commands were called by a given process.

Note that using a tool such as `RSpec::Mocks` to set expectations or outputs will bypass `#recorded_commands` unless you call the underlying method:

```ruby
allow(mock).to receive(:capture).with('somecommand').and_wrap_original do |original, *args|
  # Ensure we record the call to `somecommand`.
  original.call(*args)

  # Configure the simulated output when `somecommand` is called.
  Plumbum::Dependencies::ShellCommand::CapturedOutput.new(
    error:  '',
    output: 'OK!',
    status:  Plumbum::Dependencies::ShellCommand::Mock::MockStatus.new(exitstatus: 0)
  )
end
```

[Back to Top](#)
