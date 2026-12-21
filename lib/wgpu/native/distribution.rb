# frozen_string_literal: true

require "rbconfig"

module WGPU
  module Native
    module Distribution
      VERSION = "v29.0.1.1"
      RELEASE_BASE_URL = "https://github.com/gfx-rs/wgpu-native/releases/download/#{VERSION}"
      VERSION_COMPONENTS = VERSION.delete_prefix("v").split(".").map { |part| Integer(part, 10) }.freeze
      unless VERSION_COMPONENTS.length == 4 && VERSION_COMPONENTS.all? { |part| part.between?(0, 255) }
        raise "wgpu-native VERSION must have four byte-sized components: #{VERSION}"
      end
      # wgpuGetVersion packs vMAJOR.MINOR.PATCH.BUILD into four big-endian bytes.
      ENCODED_VERSION = VERSION_COMPONENTS.reduce(0) { |encoded, part| (encoded << 8) | part }
      UNIMPLEMENTED_CAPABILITIES = {
        compilation_info: [VERSION].freeze,
        buffer_map_state: [VERSION].freeze,
        pipeline_async: [VERSION].freeze
      }.freeze

      ARTIFACTS = [
        {
          pattern: /x86_64-linux/,
          archive: "wgpu-linux-x86_64-release.zip",
          library: "libwgpu_native.so",
          sha256: "95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a"
        },
        {
          pattern: /aarch64-linux/,
          archive: "wgpu-linux-aarch64-release.zip",
          library: "libwgpu_native.so",
          sha256: "015fcdf1dbae82e614a783cc38017e5399ae0927a889fe9b69c9b664bc61b47a"
        },
        {
          pattern: /x86_64-darwin/,
          archive: "wgpu-macos-x86_64-release.zip",
          library: "libwgpu_native.dylib",
          sha256: "8e2f7378548ddd0e2cf21e7d864dda46e953f0af724855a33778b85ead206d41"
        },
        {
          pattern: /arm64-darwin/,
          archive: "wgpu-macos-aarch64-release.zip",
          library: "libwgpu_native.dylib",
          sha256: "a5797a37b1adf720bcd5dcffb291edbbd5b7b14be0a3874c28e6393a655a7a3e"
        },
        {
          pattern: /(?:x64|x86_64)-(?:mingw|mswin)/,
          archive: "wgpu-windows-x86_64-msvc-release.zip",
          library: "wgpu_native.dll",
          sha256: "7e67d7445c42aeb85e30f88930fd8d7d83ee769e3390aeb1ada75ebf3cf78132"
        }
      ].map(&:freeze).freeze

      module_function

      # Selects the native release artifact for a Ruby platform.
      # @param platform [String] Ruby platform identifier
      # @return [Hash] artifact metadata
      # @raise [LoadError] if the platform is unsupported
      def artifact_for(platform = RUBY_PLATFORM)
        raise LoadError, unsupported_platform_message(platform) if platform.include?("musl")

        artifact = ARTIFACTS.find { |candidate| candidate[:pattern].match?(platform) }
        return artifact if artifact

        raise LoadError, unsupported_platform_message(platform)
      end

      # Returns the preferred versioned native-library cache directory.
      #
      # @param env [Hash] environment used for cache overrides
      # @param home [String] user home directory
      # @param host_os [String] host operating-system identifier
      # @return [String] absolute cache directory
      def primary_cache_dir(env: ENV, home: Dir.home, host_os: RbConfig::CONFIG["host_os"])
        override = present_value(env["WGPU_CACHE_DIR"])
        return File.join(File.expand_path(override), VERSION) if override

        xdg_cache = present_value(env["XDG_CACHE_HOME"])
        return File.join(File.expand_path(xdg_cache), "wgpu-ruby", VERSION) if xdg_cache

        File.join(default_cache_base(env:, home:, host_os:), "wgpu-ruby", VERSION)
      end

      # Returns the legacy versioned cache directory.
      #
      # @param home [String] user home directory
      # @return [String] absolute legacy cache directory
      def legacy_cache_dir(home: Dir.home)
        File.join(File.expand_path(home), ".cache", "wgpu-ruby", VERSION)
      end

      # Returns cache directories in lookup order.
      #
      # @param env [Hash] environment used for cache overrides
      # @param home [String] user home directory
      # @param host_os [String] host operating-system identifier
      # @return [Array<String>] unique cache directories
      def cache_directories(env: ENV, home: Dir.home, host_os: RbConfig::CONFIG["host_os"])
        [primary_cache_dir(env:, home:, host_os:), legacy_cache_dir(home:)].uniq
      end

      # Returns candidate cached library paths for a platform.
      #
      # @param platform [String] Ruby platform identifier
      # @param env [Hash] environment used for cache overrides
      # @param home [String] user home directory
      # @param host_os [String] host operating-system identifier
      # @return [Array<String>] candidate shared-library paths
      # @raise [LoadError] if the platform is unsupported
      def library_paths(platform: RUBY_PLATFORM, env: ENV, home: Dir.home,
                        host_os: RbConfig::CONFIG["host_os"])
        library = artifact_for(platform)[:library]
        cache_directories(env:, home:, host_os:).map { |directory| File.join(directory, "lib", library) }
      end

      # Builds the download URL for an artifact entry.
      #
      # @param artifact [Hash] entry from {ARTIFACTS}
      # @return [String] release archive URL
      def release_url(artifact)
        "#{RELEASE_BASE_URL}/#{artifact.fetch(:archive)}"
      end

      # Decodes the packed native version into a release tag.
      #
      # @param encoded_version [Integer] four-byte packed version
      # @return [String] version in +vMAJOR.MINOR.PATCH.BUILD+ form
      def version_string(encoded_version)
        components = [24, 16, 8, 0].map { |shift| (encoded_version >> shift) & 0xFF }
        "v#{components.join(".")}"
      end

      # Reports whether a native capability is implemented by the pinned release.
      # @param name [Symbol] capability name
      # @return [Boolean]
      def capability_implemented?(name)
        !UNIMPLEMENTED_CAPABILITIES.fetch(name, []).include?(VERSION)
      end

      # Builds an actionable unsupported-platform message.
      #
      # @param platform [String] Ruby platform identifier
      # @return [String] diagnostic message
      def unsupported_platform_message(platform)
        supported = ARTIFACTS.map { |artifact| artifact[:pattern].inspect }.join(", ")
        <<~MESSAGE.chomp
          Unsupported platform: #{platform}
          Supported 64-bit platforms: #{supported}
          Build wgpu-native for this host and set WGPU_LIB_PATH to the shared library.
        MESSAGE
      end

      def default_cache_base(env:, home:, host_os:)
        case host_os
        when /darwin/
          File.join(File.expand_path(home), "Library", "Caches")
        when /mingw|mswin/
          local_app_data = present_value(env["LOCALAPPDATA"])
          local_app_data || File.join(File.expand_path(home), "AppData", "Local")
        else
          File.join(File.expand_path(home), ".cache")
        end
      end
      private_class_method :default_cache_base

      def present_value(value)
        value unless value.nil? || value.empty?
      end
      private_class_method :present_value
    end

    WGPU_VERSION = Distribution::VERSION
  end
end
