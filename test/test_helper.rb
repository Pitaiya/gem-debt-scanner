# frozen_string_literal: true

$LOAD_PATH.unshift(File.expand_path("../lib", __dir__))

require "minitest/autorun"
require "tmpdir"
require "date"
require "fileutils"
require "parrot/scanners/debt"

# Minimal stand-ins for what parrot passes to a scanner: the context and the
# tracked file entries it lists.
Context = Struct.new(:root, :files, :config, :today, keyword_init: true)
FileEntry = Struct.new(:path, :real_path)

module RepoHelper
  # Writes the given files (name => content) into a temporary directory and
  # yields the directory with one entry per file, the way parrot lists them.
  def with_files(files)
    Dir.mktmpdir do |dir|
      write_files(dir, files)
      yield dir, files.keys.map { |name| FileEntry.new(name, File.join(dir, name)) }
    end
  end

  # Creates a Git checkout in a temporary directory with the given files
  # staged. Files in `untracked` are written but not added.
  def with_checkout(files, untracked: {})
    Dir.mktmpdir do |dir|
      write_files(dir, files)
      system("git", "init", "--quiet", chdir: dir) || raise("git init failed")
      system("git", "add", "--all", chdir: dir) || raise("git add failed")
      write_files(dir, untracked)
      yield dir
    end
  end

  def write_files(dir, files)
    files.each do |name, content|
      path = File.join(dir, name)
      FileUtils.mkdir_p(File.dirname(path))
      File.write(path, content)
    end
  end
end
