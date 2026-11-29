# frozen_string_literal: true

$LOAD_PATH.unshift(File.expand_path("../lib", __dir__))

require "minitest/autorun"
require "tmpdir"
require "date"
require "parrot/scanners/debt"

# Minimal stand-in for the context parrot passes to a scanner.
Context = Struct.new(:root, :config, :today, keyword_init: true)

module RepoHelper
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
