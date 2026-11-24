---
breadcrumbs:
  - name: Documentation
    path: '/'
  - name: Dependencies
    path: '/dependencies'
---

# FileSystem Dependency

The [FileSystem](./file-system) dependency wraps Ruby's native time functionality.

```ruby
file_system = Plumbum::Dependencies::FileSystem.new
text_files  = file_system.each_file('**/*.txt')
#=> an Enumerator over the matching files.

text_files.each.with_object(+'') do |file_path, report|
  file_size = file_system.read_file(file_path).length

  report << "#{file_path}: #{file_size}\n"
end
#=> returns a String containing the size of each matching file.

text_files.write_file('report.txt', report)
#=> overwrites the contents of "report.txt" with the generated String.
```

By default, a `FileSystem` wrapper uses the current working directory as its root path. You can specify a different directory by passing a `:root_path` keyword to `FileSystem.new`:

```ruby
file_system = Plumbum::Dependencies::FileSystem.new('~/tmp')
```

Any non-absolute file paths passed to the `FileSystem` dependency will be relative to the given path.

For a full list of methods defined by the `FileSystem` dependency, see the [Reference docs](../reference/plumbum/dependencies/file-system).

## Contents

- [FileSystem Exceptions](#filesystem-exceptions)
  - [FileError](#fileerror)
  - [DirectoryIsAFileError](#directoryisafileerror)
  - [DirectoryNotEmptyError](#directorynotemptyerror)
  - [DirectoryNotFoundError](#directorynotfounderror)
  - [FileAlreadyExistsError](#filealreadyexistserror)
  - [FileIsADirectoryError](#fileisadirectoryerror)
  - [FileNotFoundError](#filenotfounderror)
- [FileSystem Methods](#filesystem-methods)
  - [#copy_file](#copy_file)
  - [#create_directory](#create_directory)
  - [#delete_directory](#delete_directory)
  - [#delete_file](#delete_file)
  - [#directory?](#directory)
  - [#each_file](#each_file)
  - [#file?](#file)
  - [#read_file](#read_file)
  - [#with_tempfile](#with_tempfile)
  - [#write_file](#write_file)
- [FileSystem Mocks](#filesystem-mocks)

## FileSystem Exceptions

The `FileSystem` dependency defines the following exception classes:

### `FileError`

A generic exception class that inherits from `StandardError`. All of the other `FileSystem` exceptions inherit from `Plumbum::Dependencies::FileSystem::FileError`.

[Back to Top](#)

### `DirectoryIsAFileError`

An exception class raised when attempting to access a file as a directory.

[Back to Top](#)

### `DirectoryNotEmptyError`

An exception class raised when attempting to delete a non-empty directory.

[Back to Top](#)

### `DirectoryNotFoundError`

An exception class raised when attempting to access a non-existent directory.

[Back to Top](#)

### `FileAlreadyExistsError`

An exception class raised when attempting to overwrite an existing file.

[Back to Top](#)

### `FileIsADirectoryError`

An exception class raised when attempting to access a directory as a file.

[Back to Top](#)

### `FileNotFoundError`

An exception class raised when attempting to access a non-existent file.

[Back to Top](#)

## FileSystem Methods

The `FileSystem` dependency defines the following methods:

### `#copy_file`

The `#copy_file` method copies the contents of the source file to the destination path.

```ruby
source_path      = 'latest_report.txt'
destination_path = "reports/#{Date.today.iso8601}.txt"

file_system.copy_file(source_path, destination_path)
# Replaces the contents of the destination path with the source file contents.
```

If a file already exists at the destination path, `#copy_file` will raise a `FileAlreadyExistsError`. You can pass the `force: true` option to overwrite an existing file:

```ruby
file_system.copy_file(source_path, destination_path, force: true)
# Replaces the contents of the destination path with the source file contents,
# even if a file already exists at the destination.
```

Finally, you can pass a block to `#copy_file`. The block will be called with the contents of the source file, and the value returned by the block will be written to the destination file.

```ruby
file_system.copy_file(source_path, destination_path) do |contents|
  contents.upcase
end
# Converts the contents of the source file to all caps and writes the resulting
# string to the destination file.
```

The `#copy_file` method accepts the following options:

`:force`
: If true, overwrites the contents of an existing file at the destination path. Defaults to `false`.

[Back to Top](#)

### Create Directory

The `#create_directory` method creates a new directory at the specified path.

```ruby
directory path = "reports/#{Date.today.iso8601}"

file_system.create_directory(directory_path)
# Creates a new directory at the specified path.
```

If an intermediate directory does not exist (such as `"reports"` in the above example), the method will fail and raise a `DirectoryNotFoundError`. You can pass the `recursive: true` option to generate all intermediate directories, similar to passing the `-p` option to `mkdir`.

```ruby
file_system.create_directory(directory_path, recursive: true)
# Creates a new directory at the specified path.
```

The `#create_directory` method accepts the following options:

`:recursive`
: If true, also creates any missing intermediate directories.

[Back to Top](#)

### Delete Directory

The `#delete_directory` method removes a directory at the specified path.

```ruby
directory_path = 'reports/old'

file_system.directory?(directory_path)
#=> true

file_system.delete_directory(directory_path)

file_system.directory?(directory_path)
#=> false
```

The `#delete_directory` method will fail if the target directory is not empty. You can pass the `force: true` option to remove the directory, even if it still contains files or other directories:

```ruby
file_system.remove_directory(directory_path, force: true)
# Removes the directory at the specified path as well as any child files or
# directories.
```

Alternatively, you can pass the `recursive: true` option to remove the directory and any child or nested directories, but still fail if the directory or its descendents contain any files. This can be useful for cleaning up nested structures of empty directories, which may be left behind by some tests or by `git` commands.

```ruby
file_system.remove_directory(directory_path, recursive: true)
# Removes the directory at the specified path as well as any child directories.
```

The `#delete_directory` method accepts the following options:

`:force`
: If true, removes the directory and any child directories and files.

`:recursive`
: If true, also removes any child directories (but not files).

[Back to Top](#)

### `#delete_file`

The `#delete_file` method removes the file at the requested path.

```ruby
file_path = 'latest_report.txt'

file_system.file?(file_path)
#=> true

file_system.delete_file(file_path)

file_system.file?(file_path)
#=> false
```

The `#delete_file` method will fail if the target file does not exist or is not a file.

[Back to Top](#)

### `#directory?`

The `#directory?` method checks if the requested path is a directory.

```ruby
file_system.directory?('reports')
#=> true

file_system.directory?("reports/#{Date.today.iso8601}.txt")
#=> false
```

The `#directory?` method return true if the requested directory exists and is a directory (i.e. not a file).

[Back to Top](#)

### `#each_file`

The `#each_file` method allows you to iterate over file names matching the given pattern.

```ruby
file_system.each_file('reports/*.txt') do |file_path|
  puts file_path
end
#=> Prints the path of each file matching the pattern.
```

You can also call `#each_file` without a block, in which case it will return an `Enumerator` over the matching files.

```ruby
files = file_system.each_file('reports/*.txt')
#=> an Enumerator

files.each { |file_path| puts file_path }
#=> Prints the path of each file matching the pattern.
```

> **Important**
>
> `#each_file` will also return the paths to any directories that match the requested pattern. To ensure that only files are matched, use the [#file?](#file) method in the returned files or use a pattern that matches on file extensions (such as `reports/*.*`).

[Back to Top](#)

### `#file?`

The `#file?` method checks if the requested file exists.

```ruby
file_system.file?('reports')
#=> false

file_system.file?("reports/#{Date.today.iso8601}.txt")
#=> true
```

The `#file?` method return true if the requested file exists and is not a directory.

[Back to Top](#)

### `#read_file`

The `#read_file` method reads the contents of the file at the given path, or the contents of the given file or IO stream.

```ruby
file_system.read_file("reports/#{Date.today.iso8601}.txt")
#=> returns the contents of the requested file.

stream = StringIO.new('Greetings, programs!')
file_system.read_file(stream)
#=> "Greetings, programs!"
```

The `#read_file` method will fail if the requested file does not exist or is a directory.

[Back to Top](#)

### `#with_tempfile`

The `#with_tempfile` method creates a temporary file and passes it to the block.

```ruby
file_system.with_tempfile do |file|
  report = generate_report

  file_system.write_file(file, report)

  AttachmentService.upload("reports/#{Date.today.iso8601}.txt", report)
end
```

See the Ruby `Tempfile` class for more information.

[Back to Top](#)

### `#write_file`

The `#write_file` method writes the data to the file at the given path, or to the given file or IO stream.

```ruby
file_path = "reports/#{Date.today.iso8601}.txt"

file_system.write_file(file_path, 'Greetings, programs!')

file_system.read_file(file_path)
#=> "Greetings, programs!"
```

The `#write_file` method will fail if the parent directory does not exist, or if the requested file is a directory.

[Back to Top](#)

## FileSystem Mocks

A `FileSystem::Mock` instance models the filesystem using an in-memory data structure.

```ruby
files = {
  'attachments' => {},
  'reports'     => {
    "#{Date.today.iso8601}.txt" => 'Success!'
  }
}
mock  = Plumbum::Dependencies::FileSystem::Mock.new(files:)

mock.read_file("reports/#{Date.today.iso8601}.txt")
#=> 'Success!'
```

The mock dependency can be initialized with a `files:` Hash, which sets up the initial state of the mock file system. Directories are modeled as `Hash`es, while files are represented as either `String`s or `IO` objects.

The mock supports both flat and nested file paths, as well as a combination of both:

- `{ "reports/#{Date.today.iso8601}.txt" => 'Success!' }`
- `{ 'reports' => { "#{Date.today.iso8601}.txt" => 'Success!' } }`

File paths outside of the mock directory are not currently supported.

[Back to Top](#)
