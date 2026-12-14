require "fileutils"
require "minitest/autorun"
require "minitest/mock"
require_relative "../../bin/publish_xcframework"

class PublishTests < Minitest::Test
  def setup
    @root = Dir.mktmpdir
    @archive = File.join(@root, "FrostedUI.xcframework.zip")
    FileUtils.mkdir_p(File.join(@root, "hosted"))
    @hosted = File.join(@root, "hosted", "FrostedUI.xcframework.zip")
    @core_archive = File.join(@root, "FrostedUICore.xcframework.zip")
    @core_hosted = File.join(@root, "hosted", "FrostedUICore.xcframework.zip")
    @source = "a" * 40
    write_archive(@archive, "rebuilt", @source)
    write_archive(@hosted, "original", @source)
    write_archive(@core_archive, "rebuilt core", @source)
    write_archive(@core_hosted, "original core", @source)
    @mutations = []
    @commands = []
    @existing = false
    @wrong_parent = false
    @source_status = "behind"
    @release = { "draft" => false, "prerelease" => false, "assets" => [@archive, @core_archive].map { |path| { "name" => File.basename(path) } } }
    @manifest = FrostedRelease.manifest("whopio/frosted-ui-swift", "0.9.0", Digest::SHA256.file(@hosted).hexdigest, Digest::SHA256.file(@core_hosted).hexdigest)
    @real_run = FrostedRelease.method(:run)
  end

  def teardown
    FileUtils.remove_entry(@root)
  end

  def write_archive(path, payload, revision)
    framework = File.basename(path, ".zip")
    Dir.mktmpdir do |directory|
      FileUtils.mkdir_p(File.join(directory, framework))
      File.write(File.join(directory, "#{framework}/source-revision.txt"), revision)
      File.write(File.join(directory, "build.txt"), payload)
      FileUtils.rm_f(path)
      _, status = Open3.capture2("zip", "-qr", path, framework, "build.txt", chdir: directory)
      assert status.success?
    end
  end

  def run_command(*args, data: nil)
    return @real_run.call(*args, data: data) if args.first == "unzip"
    return args.include?("status") ? "" : @source if args.first == "git"

    @commands << args
    if args.first(3) == ["gh", "release", "download"]
      name = args[args.index("--pattern") + 1]
      FileUtils.cp(File.join(@root, "hosted", name), File.join(args.last, name))
      return ""
    end
    return "" if args.first(3) == ["gh", "release", "upload"]

    flunk "Unexpected command: #{args.first(3)}"
  end

  def api(path, payload = nil)
    if payload
      @mutations << [path, payload]
      return { "sha" => "generated" }
    end
    case path
    when %r{/releases/tags/} then @release
    when %r{/compare/} then { "status" => @source_status }
    when %r{/git/matching-refs/}
      @existing ? [{ "ref" => "refs/tags/binary/0.9.0", "object" => { "sha" => "binary" } }] : []
    when %r{/git/commits/binary} then { "parents" => [{ "sha" => @wrong_parent ? "wrong" : @source }] }
    when %r{/git/commits/} then { "tree" => { "sha" => "source-tree" } }
    when %r{/contents/Package.swift} then { "content" => Base64.strict_encode64(@manifest) }
    when %r{/commits/} then { "sha" => @source }
    else flunk "Unexpected API request: #{path}"
    end
  end

  def publish(extra_args = [])
    FrostedRelease.stub(:run, method(:run_command)) do
      FrostedRelease.stub(:api, method(:api)) do
        FrostedRelease.main(["0.9.0", @archive] + extra_args)
      end
    end
  end

  def test_interrupted_upload_uses_hosted_checksum_and_preserves_source_tree
    publish
    tree = @mutations.first.last
    assert_equal "source-tree", tree.fetch("base_tree")
    assert_equal [{ "path" => "Package.swift", "mode" => "100644", "type" => "blob", "content" => @manifest }], tree.fetch("tree")
    assert_equal "refs/tags/binary/0.9.0", @mutations.last.last.fetch("ref")
    refute @commands.any? { |args| args[2] == "upload" }
  end

  def test_interrupted_publication_uploads_only_missing_core
    @release["assets"] = [{ "name" => File.basename(@archive) }]
    publish
    uploads = @commands.select { |args| args[2] == "upload" }
    assert_equal 1, uploads.length
    assert_includes uploads.first, @core_archive
    expected = FrostedRelease.manifest("whopio/frosted-ui-swift", "0.9.0",
                                     Digest::SHA256.file(@hosted).hexdigest,
                                     Digest::SHA256.file(@core_archive).hexdigest)
    assert_equal expected, @mutations.first.last.fetch("tree").first.fetch("content")
  end

  def test_core_archive_from_other_source_is_rejected
    write_archive(@core_archive, "wrong core", "b" * 40)
    assert_match(/does not match/, assert_raises(RuntimeError) { publish }.message)
    assert_empty @commands
    assert_empty @mutations
  end

  def test_completed_publication_is_idempotent
    @existing = true
    publish
    assert_empty @mutations
  end

  def test_existing_tag_from_other_source_is_not_replaced
    @existing = true
    @wrong_parent = true
    assert_match(/Existing binary tag differs/, assert_raises(RuntimeError) { publish }.message)
    assert_empty @mutations
  end

  def test_existing_tag_with_other_manifest_is_not_replaced
    @existing = true
    @manifest = "different manifest"
    assert_match(/Existing binary tag differs/, assert_raises(RuntimeError) { publish }.message)
    assert_empty @mutations
  end

  def test_source_outside_main_is_rejected_before_upload
    @source_status = "diverged"
    assert_match(/must be on main/, assert_raises(RuntimeError) { publish }.message)
    assert_empty @mutations
    assert_empty @commands
  end

  def test_archive_from_other_source_is_rejected
    assert_match(/does not match/, assert_raises(RuntimeError) { FrostedRelease.validate_archive(@archive, "b" * 40) }.message)
  end

  def test_hosted_archive_from_other_source_is_rejected
    write_archive(@hosted, "wrong build", "b" * 40)
    assert_match(/does not match/, assert_raises(RuntimeError) { publish }.message)
    assert_empty @mutations
  end

  def test_new_upload_uses_local_checksum
    @release["assets"] = []
    publish
    assert @commands.any? { |args| args[2] == "upload" }
    expected = FrostedRelease.manifest("whopio/frosted-ui-swift", "0.9.0", Digest::SHA256.file(@archive).hexdigest, Digest::SHA256.file(@core_archive).hexdigest)
    assert_equal expected, @mutations.first.last.fetch("tree").first.fetch("content")
  end

  def test_immutable_release_without_archive_is_rejected
    @release["assets"] = []
    @release["immutable"] = true
    assert_match(/immutable/, assert_raises(RuntimeError) { publish }.message)
    assert_empty @commands
    assert_empty @mutations
  end

  def test_prepare_only_does_not_access_github
    path = File.join(@root, "Package.swift")
    publish(["--prepare-only", path])
    assert_equal FrostedRelease.manifest("whopio/frosted-ui-swift", "0.9.0", Digest::SHA256.file(@archive).hexdigest, Digest::SHA256.file(@core_archive).hexdigest), File.read(path)
    assert_empty @commands
    assert_empty @mutations
  end
end
