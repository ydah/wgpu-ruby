# frozen_string_literal: true

require "tempfile"

RSpec.describe WGPU::Native, :skip_gpu_check do
  describe "enum mappings" do
    it "matches v29 async status enums" do
      expect(WGPU::Native::RequestAdapterStatus[2]).to eq(:callback_cancelled)
      expect(WGPU::Native::RequestDeviceStatus[3]).to eq(:error)
      expect(WGPU::Native::CreatePipelineAsyncStatus[3]).to eq(:validation_error)
      expect(WGPU::Native::MapAsyncStatus[4]).to eq(:aborted)
      expect(WGPU::Native::QueueWorkDoneStatus[2]).to eq(:callback_cancelled)
      expect(WGPU::Native::PopErrorScopeStatus[2]).to eq(:callback_cancelled)
      expect(WGPU::Native::PopErrorScopeStatus[3]).to eq(:error)
    end

    it "defines callback and wait enums" do
      expect(WGPU::Native::CallbackMode[:wait_any_only]).to eq(1)
      expect(WGPU::Native::CallbackMode[:allow_process_events]).to eq(2)
      expect(WGPU::Native::CallbackMode[:allow_spontaneous]).to eq(3)

      expect(WGPU::Native::WaitStatus[:success]).to eq(1)
      expect(WGPU::Native::WaitStatus[:timed_out]).to eq(2)
      expect(WGPU::Native::WaitStatus[:error]).to eq(3)
    end
  end

  describe "callback info layout" do
    it "uses userdata1/2 fields with expected sizes" do
      expect(WGPU::Native::RequestAdapterCallbackInfo.members).to include(:userdata1, :userdata2)
      expect(WGPU::Native::RequestDeviceCallbackInfo.members).to include(:userdata1, :userdata2)
      expect(WGPU::Native::CreateComputePipelineAsyncCallbackInfo.members).to include(:userdata1, :userdata2)
      expect(WGPU::Native::CreateRenderPipelineAsyncCallbackInfo.members).to include(:userdata1, :userdata2)
      expect(WGPU::Native::BufferMapCallbackInfo.members).to include(:userdata1, :userdata2)
      expect(WGPU::Native::DeviceLostCallbackInfo.members).to include(:userdata1, :userdata2)
      expect(WGPU::Native::UncapturedErrorCallbackInfo.members).to include(:userdata1, :userdata2)

      expect(WGPU::Native::RequestAdapterCallbackInfo.size).to eq(40)
      expect(WGPU::Native::RequestDeviceCallbackInfo.size).to eq(40)
      expect(WGPU::Native::CreateComputePipelineAsyncCallbackInfo.size).to eq(40)
      expect(WGPU::Native::CreateRenderPipelineAsyncCallbackInfo.size).to eq(40)
      expect(WGPU::Native::BufferMapCallbackInfo.size).to eq(40)
      expect(WGPU::Native::DeviceLostCallbackInfo.size).to eq(40)
      expect(WGPU::Native::UncapturedErrorCallbackInfo.size).to eq(32)
      expect(WGPU::Native::QueueWorkDoneCallbackInfo.size).to eq(40)
      expect(WGPU::Native::CompilationInfoCallbackInfo.size).to eq(40)
    end

    it "keeps callback fields at ABI-stable offsets" do
      pointer_size = FFI::Pointer.size
      callback_info = WGPU::Native::RequestAdapterCallbackInfo

      expect(callback_info.offset_of(:next_in_chain)).to eq(0)
      expect(callback_info.offset_of(:mode)).to eq(pointer_size)
      expect(callback_info.offset_of(:callback)).to eq(pointer_size * 2)
      expect(callback_info.offset_of(:userdata1)).to eq(pointer_size * 3)
      expect(callback_info.offset_of(:userdata2)).to eq(pointer_size * 4)
    end

    it "keeps StringView fields at pointer-sized offsets" do
      expect(WGPU::Native::StringView.offset_of(:data)).to eq(0)
      expect(WGPU::Native::StringView.offset_of(:length)).to eq(FFI::Pointer.size)
    end
  end

  describe "future API types" do
    it "defines future structs" do
      expect(WGPU::Native::Future.size).to eq(8)
      expect(WGPU::Native::FutureWaitInfo.members).to eq([:future, :completed])
      expect(WGPU::Native::FutureWaitInfo.size).to eq(16)
    end

    it "binds the v27 asynchronous pipeline creation functions" do
      expect(WGPU::Native).to respond_to(:wgpuDeviceCreateComputePipelineAsync)
      expect(WGPU::Native).to respond_to(:wgpuDeviceCreateRenderPipelineAsync)
    end
  end

  describe "texture view descriptor layout" do
    it "includes the v27 usage field at the ABI-stable offset" do
      descriptor = WGPU::Native::TextureViewDescriptor

      expect(descriptor.members.last).to eq(:usage)
      expect(descriptor.offset_of(:usage)).to eq(56)
      expect(descriptor.size).to eq(64)
    end
  end

  describe "v29 struct layouts" do
    it "matches structs whose layout changed from v27" do
      {
        WGPU::Native::InstanceDescriptor => [32, { required_limits: 24 }],
        WGPU::Native::AdapterInfo => [96, { subgroup_max_size: 92 }],
        WGPU::Native::BindGroupLayoutEntry => [120, { binding_array_size: 24, buffer: 32 }],
        WGPU::Native::PipelineLayoutDescriptor => [48, { immediate_size: 40 }],
        WGPU::Native::PassTimestampWrites => [24, { query_set: 8 }],
        WGPU::Native::ComputeState => [48, { constants: 40 }],
        WGPU::Native::RenderPassDepthStencilAttachment => [48, { view: 8 }],
        WGPU::Native::VertexBufferLayout => [40, { step_mode: 8 }],
        WGPU::Native::VertexAttribute => [32, { format: 8 }],
        WGPU::Native::SupportedLimits => [152, { limits: 8 }]
      }.each do |struct, (size, offsets)|
        expect(struct.size).to eq(size), struct.name
        offsets.each { |field, offset| expect(struct.offset_of(field)).to eq(offset), "#{struct.name}##{field}" }
      end
      expect(WGPU::Native::Limits.offset_of(:max_immediate_size)).to eq(140)
    end
  end

  describe "runtime capability checks" do
    it "reports availability from bound functions" do
      expect(WGPU::Native.future_api?).to eq(
        WGPU::Native.optional_function_available?(:wgpuInstanceWaitAny)
      )
      expect(WGPU::Native.device_poll_available?).to eq(
        WGPU::Native.optional_function_available?(:wgpuDevicePoll)
      )
      expect(WGPU::Native.pipeline_async_available?).to be(false)
    end

    it "loads missing optional symbols and raises only when called" do
      library = Module.new do
        extend FFI::Library
        extend WGPU::Native::OptionalFunctions
        ffi_lib FFI::Library::LIBC
      end

      expect do
        library.attach_optional_function(:wgpuDefinitelyMissingForSpec, [], :void)
      end.not_to raise_error
      expect(library.optional_function_available?(:wgpuDefinitelyMissingForSpec)).to be(false)
      expect { library.wgpuDefinitelyMissingForSpec }.to raise_error(
        WGPU::Error,
        /Optional wgpu-native function wgpuDefinitelyMissingForSpec is unavailable/
      )
    end
  end

  describe WGPU::Native::AbiVerifier do
    it "uses the repository fixture before a downloaded header" do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with("WGPU_HEADER_PATH").and_return(nil)

      expect(described_class.default_header_path).to eq(described_class.fixture_header_path)
    end

    it "matches every Ruby FFI enum and the loaded library version" do
      expect(described_class.new.verify!).to be(true)
    end

    it "reports enum differences from the pinned fixture" do
      source = File.read(described_class.fixture_header_path)
      changed = source.sub(
        "WGPUAdapterType_DiscreteGPU = 0x00000001",
        "WGPUAdapterType_DiscreteGPU = 0x00000009"
      )

      Tempfile.create(["webgpu-enum-difference", ".h"]) do |header|
        header.write(changed)
        header.flush

        expect { described_class.new(header_path: header.path).verify! }
          .to raise_error(WGPU::Error, /AdapterType:.*discretegpu=1 \(header 9\)/)
      end
    end

    it "reports the loaded library version when it differs from the pin" do
      native = Module.new
      native.define_singleton_method(:wgpuGetVersion) { 0x1A000400 }

      expect { described_class.new(native:).verify! }
        .to raise_error(
          WGPU::Error,
          /runtime v26\.0\.4\.0 \(0x1a000400\).*pinned v29\.0\.1\.1 \(0x1d000101\)/
        )
    end
  end
end
