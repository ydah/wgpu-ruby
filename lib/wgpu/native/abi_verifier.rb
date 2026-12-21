# frozen_string_literal: true

module WGPU
  module Native
    class AbiVerifier
      FORCE32_KEY = "force32"
      EXTENSION_ENTRIES = {
        "SType" => %w[invalid shadersourceglsl],
        "FeatureName" => %w[
          immediates textureadapterspecificformatfeatures multidrawindirectcount
          vertexwritablestorage texturebindingarray
          sampledtextureandstoragebufferarraynonuniformindexing pipelinestatisticsquery
          storageresourcebindingarray partiallyboundbindingarray textureformat16bitnorm
          texturecompressionastchdr mappableprimarybuffers bufferbindingarray
          storagetexturearraynonuniformindexing addressmodeclamptozero
          addressmodeclamptoborder polygonmodeline polygonmodepoint
          conservativerasterization cleartexture multiview vertexattribute64bit
          textureformatnv12 rayquery shaderf64 shaderi16 shaderearlydepthtest subgroup
          subgroupvertex subgroupbarrier timestampqueryinsideencoders
          timestampqueryinsidepasses shaderint64 shaderfloat32atomic textureatomic
          textureformatp010 pipelinecache shaderint64atomicminmax
          shaderint64atomicallops textureint64atomic shaderbarycentrics
          selectivemultiview multisamplearray cooperativematrix shaderpervertex
          shaderdrawindex accelerationstructurebindingarray memorydecorationcoherent
          memorydecorationvolatile
        ],
        "SurfaceGetCurrentTextureStatus" => %w[occluded]
      }.freeze

      # Creates a verifier for a header and native binding.
      # @param header_path [String, nil] header fixture to compare
      # @param native [Module] native binding module
      def initialize(header_path: nil, native: Native)
        @header_path = header_path || self.class.default_header_path
        @native = native
      end

      # Verifies the runtime version and Ruby enum ABI against the header.
      # @return [true]
      # @raise [WGPU::Error] when differences are detected
      def verify!
        differences = enum_differences
        version_difference = native_version_difference
        differences.unshift(version_difference) if version_difference
        return true if differences.empty?

        raise WGPU::Error, "wgpu-native ABI differences:\n#{differences.join("\n")}"
      end

      # Compares Ruby enum values with the pinned native header.
      #
      # @return [Array<String>] human-readable differences
      def enum_differences
        header_enums = parse_header
        ruby_enums.filter_map do |name, mapping|
          header_mapping = header_enums[name]
          next unless header_mapping

          compare_enum(name, ruby_mapping(mapping), header_mapping)
        end
      end

      # Locates the pinned header used for ABI verification.
      # @return [String] absolute header path
      # @raise [WGPU::Error] if no header is available
      def self.default_header_path
        override = ENV["WGPU_HEADER_PATH"]
        return File.expand_path(override) if override && !override.empty?

        fixture = fixture_header_path
        return fixture if File.file?(fixture)

        candidates = Distribution.cache_directories.map do |cache_dir|
          File.join(cache_dir, "include", "webgpu", "webgpu.h")
        end
        path = candidates.find { |candidate| File.file?(candidate) }
        return path if path

        raise WGPU::Error, <<~MSG.chomp
          Pinned #{Distribution::VERSION} webgpu.h was not found.
          Restore the repository ABI fixture, run `bundle exec rake wgpu:install`,
          or set WGPU_HEADER_PATH.
          Searched: #{([fixture] + candidates).join(", ")}
        MSG
      end

      # Returns the repository's pinned enum fixture path.
      #
      # @return [String] absolute header fixture path
      def self.fixture_header_path
        File.expand_path("fixtures/webgpu-#{Distribution::VERSION}-enums.h", __dir__)
      end

      private

      def native_version_difference
        actual = @native.wgpuGetVersion
        expected = Distribution::ENCODED_VERSION
        return if actual == expected

        "version: runtime #{Distribution.version_string(actual)} (0x#{format("%08x", actual)}) " \
          "does not match pinned #{Distribution::VERSION} (0x#{format("%08x", expected)})"
      end

      def parse_header
        source = File.read(@header_path)
        source.scan(
          /typedef enum WGPU(\w+)\s*\{(.*?)\}\s*WGPU\1(?:\s+WGPU_ENUM_ATTRIBUTE)?;/m
        ).to_h do |name, body|
          entries = body.scan(
            /WGPU#{Regexp.escape(name)}_([A-Za-z0-9_]+)\s*=\s*(0x[0-9A-Fa-f]+|\d+)/
          ).to_h { |entry, value| [normalize(entry), Integer(value)] }
          entries.delete(FORCE32_KEY)
          [name, entries]
        end
      end

      def ruby_enums
        @native.constants(false).sort.filter_map do |constant_name|
          value = @native.const_get(constant_name)
          [constant_name.to_s, value.to_h] if value.is_a?(FFI::Enum)
        end
      end

      def ruby_mapping(mapping)
        mapping.to_h { |key, value| [normalize(key), value] }
      end

      def normalize(name)
        normalized = name.to_s.delete("_").downcase
        normalized.sub(/\A([123])d/, 'd\1')
      end

      def compare_enum(name, ruby_mapping, header_mapping)
        missing = header_mapping.keys - ruby_mapping.keys
        extra = ruby_mapping.keys - header_mapping.keys - EXTENSION_ENTRIES.fetch(name, [])
        wrong = (header_mapping.keys & ruby_mapping.keys).filter_map do |key|
          next if header_mapping[key] == ruby_mapping[key]

          "#{key}=#{ruby_mapping[key]} (header #{header_mapping[key]})"
        end
        return if missing.empty? && extra.empty? && wrong.empty?

        "#{name}: missing=#{missing.inspect}, extra=#{extra.inspect}, mismatched=#{wrong.inspect}"
      end
    end
  end
end
