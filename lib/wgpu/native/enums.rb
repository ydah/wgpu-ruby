# frozen_string_literal: true

module WGPU
  module Native
    SType = enum(
      :invalid, 0x00000000,
      :shader_source_spirv, 0x00000001,
      :shader_source_wgsl, 0x00000002,
      :render_pass_max_draw_count, 0x00000003,
      :surface_source_metal_layer, 0x00000004,
      :surface_source_windows_hwnd, 0x00000005,
      :surface_source_xlib_window, 0x00000006,
      :surface_source_wayland_surface, 0x00000007,
      :surface_source_android_native_window, 0x00000008,
      :surface_source_xcb_window, 0x00000009,
      :surface_color_management, 0x0000000A,
      :request_adapter_webxr_options, 0x0000000B,
      :texture_component_swizzle_descriptor, 0x0000000C,
      :external_texture_binding_layout, 0x0000000D,
      :external_texture_binding_entry, 0x0000000E,
      :compatibility_mode_limits, 0x0000000F,
      :texture_binding_view_dimension, 0x00000010,
      :shader_source_glsl, 0x00030003
    )

    BackendType = enum(
      :undefined, 0x00000000,
      :null, 0x00000001,
      :webgpu, 0x00000002,
      :d3d11, 0x00000003,
      :d3d12, 0x00000004,
      :metal, 0x00000005,
      :vulkan, 0x00000006,
      :opengl, 0x00000007,
      :opengles, 0x00000008
    )

    AdapterType = enum(
      :discrete_gpu, 0x00000001,
      :integrated_gpu, 0x00000002,
      :cpu, 0x00000003,
      :unknown, 0x00000004
    )

    PowerPreference = enum(
      :undefined, 0x00000000,
      :low_power, 0x00000001,
      :high_performance, 0x00000002
    )

    FeatureLevel = enum(
      :undefined, 0x00000000,
      :compatibility, 0x00000001,
      :core, 0x00000002
    )

    RequestAdapterStatus = enum(
      :success, 0x00000001,
      :callback_cancelled, 0x00000002,
      :unavailable, 0x00000003,
      :error, 0x00000004
    )

    RequestDeviceStatus = enum(
      :success, 0x00000001,
      :callback_cancelled, 0x00000002,
      :error, 0x00000003
    )

    CreatePipelineAsyncStatus = enum(
      :success, 0x00000001,
      :callback_cancelled, 0x00000002,
      :validation_error, 0x00000003,
      :internal_error, 0x00000004
    )

    DeviceLostReason = enum(
      :unknown, 0x00000001,
      :destroyed, 0x00000002,
      :callback_cancelled, 0x00000003,
      :failed_creation, 0x00000004
    )

    BufferMapState = enum(
      :unmapped, 0x00000001,
      :pending, 0x00000002,
      :mapped, 0x00000003
    )

    CallbackMode = enum(
      :wait_any_only, 0x00000001,
      :allow_process_events, 0x00000002,
      :allow_spontaneous, 0x00000003
    )

    MapAsyncStatus = enum(
      :success, 0x00000001,
      :callback_cancelled, 0x00000002,
      :error, 0x00000003,
      :aborted, 0x00000004
    )

    BufferUsage = {
      none: 0x0000000000000000,
      map_read: 0x0000000000000001,
      map_write: 0x0000000000000002,
      copy_src: 0x0000000000000004,
      copy_dst: 0x0000000000000008,
      index: 0x0000000000000010,
      vertex: 0x0000000000000020,
      uniform: 0x0000000000000040,
      storage: 0x0000000000000080,
      indirect: 0x0000000000000100,
      query_resolve: 0x0000000000000200
    }.freeze

    MapMode = {
      none: 0x0000000000000000,
      read: 0x0000000000000001,
      write: 0x0000000000000002
    }.freeze

    ShaderStage = {
      none: 0x0000000000000000,
      vertex: 0x0000000000000001,
      fragment: 0x0000000000000002,
      compute: 0x0000000000000004
    }.freeze

    TextureFormat = enum(
      :undefined, 0x00000000,
      :r8_unorm, 0x00000001,
      :r8_snorm, 0x00000002,
      :r8_uint, 0x00000003,
      :r8_sint, 0x00000004,
      :r16_unorm, 0x00000005,
      :r16_snorm, 0x00000006,
      :r16_uint, 0x00000007,
      :r16_sint, 0x00000008,
      :r16_float, 0x00000009,
      :rg8_unorm, 0x0000000A,
      :rg8_snorm, 0x0000000B,
      :rg8_uint, 0x0000000C,
      :rg8_sint, 0x0000000D,
      :r32_float, 0x0000000E,
      :r32_uint, 0x0000000F,
      :r32_sint, 0x00000010,
      :rg16_unorm, 0x00000011,
      :rg16_snorm, 0x00000012,
      :rg16_uint, 0x00000013,
      :rg16_sint, 0x00000014,
      :rg16_float, 0x00000015,
      :rgba8_unorm, 0x00000016,
      :rgba8_unorm_srgb, 0x00000017,
      :rgba8_snorm, 0x00000018,
      :rgba8_uint, 0x00000019,
      :rgba8_sint, 0x0000001A,
      :bgra8_unorm, 0x0000001B,
      :bgra8_unorm_srgb, 0x0000001C,
      :rgb10a2_uint, 0x0000001D,
      :rgb10a2_unorm, 0x0000001E,
      :rg11b10_ufloat, 0x0000001F,
      :rgb9e5_ufloat, 0x00000020,
      :rg32_float, 0x00000021,
      :rg32_uint, 0x00000022,
      :rg32_sint, 0x00000023,
      :rgba16_unorm, 0x00000024,
      :rgba16_snorm, 0x00000025,
      :rgba16_uint, 0x00000026,
      :rgba16_sint, 0x00000027,
      :rgba16_float, 0x00000028,
      :rgba32_float, 0x00000029,
      :rgba32_uint, 0x0000002A,
      :rgba32_sint, 0x0000002B,
      :stencil8, 0x0000002C,
      :depth16_unorm, 0x0000002D,
      :depth24_plus, 0x0000002E,
      :depth24_plus_stencil8, 0x0000002F,
      :depth32_float, 0x00000030,
      :depth32_float_stencil8, 0x00000031,
      :bc1_rgba_unorm, 0x00000032,
      :bc1_rgba_unorm_srgb, 0x00000033,
      :bc2_rgba_unorm, 0x00000034,
      :bc2_rgba_unorm_srgb, 0x00000035,
      :bc3_rgba_unorm, 0x00000036,
      :bc3_rgba_unorm_srgb, 0x00000037,
      :bc4_r_unorm, 0x00000038,
      :bc4_r_snorm, 0x00000039,
      :bc5_rg_unorm, 0x0000003A,
      :bc5_rg_snorm, 0x0000003B,
      :bc6h_rgb_ufloat, 0x0000003C,
      :bc6h_rgb_float, 0x0000003D,
      :bc7_rgba_unorm, 0x0000003E,
      :bc7_rgba_unorm_srgb, 0x0000003F,
      :etc2_rgb8_unorm, 0x00000040,
      :etc2_rgb8_unorm_srgb, 0x00000041,
      :etc2_rgb8a1_unorm, 0x00000042,
      :etc2_rgb8a1_unorm_srgb, 0x00000043,
      :etc2_rgba8_unorm, 0x00000044,
      :etc2_rgba8_unorm_srgb, 0x00000045,
      :eac_r11_unorm, 0x00000046,
      :eac_r11_snorm, 0x00000047,
      :eac_rg11_unorm, 0x00000048,
      :eac_rg11_snorm, 0x00000049,
      :astc_4x4_unorm, 0x0000004A,
      :astc_4x4_unorm_srgb, 0x0000004B,
      :astc_5x4_unorm, 0x0000004C,
      :astc_5x4_unorm_srgb, 0x0000004D,
      :astc_5x5_unorm, 0x0000004E,
      :astc_5x5_unorm_srgb, 0x0000004F,
      :astc_6x5_unorm, 0x00000050,
      :astc_6x5_unorm_srgb, 0x00000051,
      :astc_6x6_unorm, 0x00000052,
      :astc_6x6_unorm_srgb, 0x00000053,
      :astc_8x5_unorm, 0x00000054,
      :astc_8x5_unorm_srgb, 0x00000055,
      :astc_8x6_unorm, 0x00000056,
      :astc_8x6_unorm_srgb, 0x00000057,
      :astc_8x8_unorm, 0x00000058,
      :astc_8x8_unorm_srgb, 0x00000059,
      :astc_10x5_unorm, 0x0000005A,
      :astc_10x5_unorm_srgb, 0x0000005B,
      :astc_10x6_unorm, 0x0000005C,
      :astc_10x6_unorm_srgb, 0x0000005D,
      :astc_10x8_unorm, 0x0000005E,
      :astc_10x8_unorm_srgb, 0x0000005F,
      :astc_10x10_unorm, 0x00000060,
      :astc_10x10_unorm_srgb, 0x00000061,
      :astc_12x10_unorm, 0x00000062,
      :astc_12x10_unorm_srgb, 0x00000063,
      :astc_12x12_unorm, 0x00000064,
      :astc_12x12_unorm_srgb, 0x00000065
    )

    PrimitiveTopology = enum(
      :undefined, 0x00000000,
      :point_list, 0x00000001,
      :line_list, 0x00000002,
      :line_strip, 0x00000003,
      :triangle_list, 0x00000004,
      :triangle_strip, 0x00000005
    )

    LoadOp = enum(
      :undefined, 0x00000000,
      :load, 0x00000001,
      :clear, 0x00000002
    )

    StoreOp = enum(
      :undefined, 0x00000000,
      :store, 0x00000001,
      :discard, 0x00000002
    )

    TextureDimension = enum(
      :undefined, 0x00000000,
      :d1, 0x00000001,
      :d2, 0x00000002,
      :d3, 0x00000003
    )

    TextureUsage = {
      none: 0x0000000000000000,
      copy_src: 0x0000000000000001,
      copy_dst: 0x0000000000000002,
      texture_binding: 0x0000000000000004,
      storage_binding: 0x0000000000000008,
      render_attachment: 0x0000000000000010,
      transient_attachment: 0x0000000000000020
    }.freeze

    VertexFormat = enum(
      :uint8, 0x00000001,
      :uint8x2, 0x00000002,
      :uint8x4, 0x00000003,
      :sint8, 0x00000004,
      :sint8x2, 0x00000005,
      :sint8x4, 0x00000006,
      :unorm8, 0x00000007,
      :unorm8x2, 0x00000008,
      :unorm8x4, 0x00000009,
      :snorm8, 0x0000000A,
      :snorm8x2, 0x0000000B,
      :snorm8x4, 0x0000000C,
      :uint16, 0x0000000D,
      :uint16x2, 0x0000000E,
      :uint16x4, 0x0000000F,
      :sint16, 0x00000010,
      :sint16x2, 0x00000011,
      :sint16x4, 0x00000012,
      :unorm16, 0x00000013,
      :unorm16x2, 0x00000014,
      :unorm16x4, 0x00000015,
      :snorm16, 0x00000016,
      :snorm16x2, 0x00000017,
      :snorm16x4, 0x00000018,
      :float16, 0x00000019,
      :float16x2, 0x0000001A,
      :float16x4, 0x0000001B,
      :float32, 0x0000001C,
      :float32x2, 0x0000001D,
      :float32x3, 0x0000001E,
      :float32x4, 0x0000001F,
      :uint32, 0x00000020,
      :uint32x2, 0x00000021,
      :uint32x3, 0x00000022,
      :uint32x4, 0x00000023,
      :sint32, 0x00000024,
      :sint32x2, 0x00000025,
      :sint32x3, 0x00000026,
      :sint32x4, 0x00000027,
      :unorm10_10_10_2, 0x00000028,
      :unorm8x4_bgra, 0x00000029
    )

    IndexFormat = enum(
      :undefined, 0x00000000,
      :uint16, 0x00000001,
      :uint32, 0x00000002
    )

    BufferBindingType = enum(
      :binding_not_used, 0x00000000,
      :undefined, 0x00000001,
      :uniform, 0x00000002,
      :storage, 0x00000003,
      :read_only_storage, 0x00000004
    )

    SamplerBindingType = enum(
      :binding_not_used, 0x00000000,
      :undefined, 0x00000001,
      :filtering, 0x00000002,
      :non_filtering, 0x00000003,
      :comparison, 0x00000004
    )

    TextureSampleType = enum(
      :binding_not_used, 0x00000000,
      :undefined, 0x00000001,
      :float, 0x00000002,
      :unfilterable_float, 0x00000003,
      :depth, 0x00000004,
      :sint, 0x00000005,
      :uint, 0x00000006
    )

    StorageTextureAccess = enum(
      :binding_not_used, 0x00000000,
      :undefined, 0x00000001,
      :write_only, 0x00000002,
      :read_only, 0x00000003,
      :read_write, 0x00000004
    )

    TextureViewDimension = enum(
      :undefined, 0x00000000,
      :d1, 0x00000001,
      :d2, 0x00000002,
      :d2_array, 0x00000003,
      :cube, 0x00000004,
      :cube_array, 0x00000005,
      :d3, 0x00000006
    )

    TextureAspect = enum(
      :undefined, 0x00000000,
      :all, 0x00000001,
      :stencil_only, 0x00000002,
      :depth_only, 0x00000003
    )

    AddressMode = enum(
      :undefined, 0x00000000,
      :clamp_to_edge, 0x00000001,
      :repeat, 0x00000002,
      :mirror_repeat, 0x00000003
    )

    FilterMode = enum(
      :undefined, 0x00000000,
      :nearest, 0x00000001,
      :linear, 0x00000002
    )

    MipmapFilterMode = enum(
      :undefined, 0x00000000,
      :nearest, 0x00000001,
      :linear, 0x00000002
    )

    CompareFunction = enum(
      :undefined, 0x00000000,
      :never, 0x00000001,
      :less, 0x00000002,
      :equal, 0x00000003,
      :less_equal, 0x00000004,
      :greater, 0x00000005,
      :not_equal, 0x00000006,
      :greater_equal, 0x00000007,
      :always, 0x00000008
    )

    FrontFace = enum(
      :undefined, 0x00000000,
      :ccw, 0x00000001,
      :cw, 0x00000002
    )

    CullMode = enum(
      :undefined, 0x00000000,
      :none, 0x00000001,
      :front, 0x00000002,
      :back, 0x00000003
    )

    BlendFactor = enum(
      :undefined, 0x00000000,
      :zero, 0x00000001,
      :one, 0x00000002,
      :src, 0x00000003,
      :one_minus_src, 0x00000004,
      :src_alpha, 0x00000005,
      :one_minus_src_alpha, 0x00000006,
      :dst, 0x00000007,
      :one_minus_dst, 0x00000008,
      :dst_alpha, 0x00000009,
      :one_minus_dst_alpha, 0x0000000A,
      :src_alpha_saturated, 0x0000000B,
      :constant, 0x0000000C,
      :one_minus_constant, 0x0000000D,
      :src1, 0x0000000E,
      :one_minus_src1, 0x0000000F,
      :src1_alpha, 0x00000010,
      :one_minus_src1_alpha, 0x00000011
    )

    BlendOperation = enum(
      :undefined, 0x00000000,
      :add, 0x00000001,
      :subtract, 0x00000002,
      :reverse_subtract, 0x00000003,
      :min, 0x00000004,
      :max, 0x00000005
    )

    ColorWriteMask = {
      none: 0x00000000,
      red: 0x00000001,
      green: 0x00000002,
      blue: 0x00000004,
      alpha: 0x00000008,
      all: 0x0000000F
    }.freeze

    VertexStepMode = enum(
      :undefined, 0x00000000,
      :vertex, 0x00000001,
      :instance, 0x00000002
    )

    StencilOperation = enum(
      :undefined, 0x00000000,
      :keep, 0x00000001,
      :zero, 0x00000002,
      :replace, 0x00000003,
      :invert, 0x00000004,
      :increment_clamp, 0x00000005,
      :decrement_clamp, 0x00000006,
      :increment_wrap, 0x00000007,
      :decrement_wrap, 0x00000008
    )

    PresentMode = enum(
      :undefined, 0x00000000,
      :fifo, 0x00000001,
      :fifo_relaxed, 0x00000002,
      :immediate, 0x00000003,
      :mailbox, 0x00000004
    )

    CompositeAlphaMode = enum(
      :auto, 0x00000000,
      :opaque, 0x00000001,
      :premultiplied, 0x00000002,
      :unpremultiplied, 0x00000003,
      :inherit, 0x00000004
    )

    SurfaceGetCurrentTextureStatus = enum(
      :success_optimal, 0x00000001,
      :success_suboptimal, 0x00000002,
      :timeout, 0x00000003,
      :outdated, 0x00000004,
      :lost, 0x00000005,
      :error, 0x00000006,
      # wgpu-native extension from wgpu.h.
      :occluded, 0x00030001
    )

    QueryType = enum(
      :occlusion, 0x00000001,
      :timestamp, 0x00000002
    )

    ErrorFilter = enum(
      :validation, 0x00000001,
      :out_of_memory, 0x00000002,
      :internal, 0x00000003
    )

    ErrorType = enum(
      :no_error, 0x00000001,
      :validation, 0x00000002,
      :out_of_memory, 0x00000003,
      :internal, 0x00000004,
      :unknown, 0x00000005
    )

    PopErrorScopeStatus = enum(
      :success, 0x00000001,
      :callback_cancelled, 0x00000002,
      :error, 0x00000003
    )

    WaitStatus = enum(
      :success, 0x00000001,
      :timed_out, 0x00000002,
      :error, 0x00000003
    )

    QueueWorkDoneStatus = enum(
      :success, 0x00000001,
      :callback_cancelled, 0x00000002,
      :error, 0x00000003
    )

    CompilationInfoRequestStatus = enum(
      :success, 0x00000001,
      :callback_cancelled, 0x00000002
    )

    CompilationMessageType = enum(
      :error, 0x00000001,
      :warning, 0x00000002,
      :info, 0x00000003
    )

    LogLevel = enum(
      :off, 0x00000000,
      :error, 0x00000001,
      :warn, 0x00000002,
      :info, 0x00000003,
      :debug, 0x00000004,
      :trace, 0x00000005
    )

    FeatureName = enum(
      :core_features_and_limits, 0x00000001,
      :depth_clip_control, 0x00000002,
      :depth32_float_stencil8, 0x00000003,
      :texture_compression_bc, 0x00000004,
      :texture_compression_bc_sliced_3d, 0x00000005,
      :texture_compression_etc2, 0x00000006,
      :texture_compression_astc, 0x00000007,
      :texture_compression_astc_sliced_3d, 0x00000008,
      :timestamp_query, 0x00000009,
      :indirect_first_instance, 0x0000000A,
      :shader_f16, 0x0000000B,
      :rg11b10_ufloat_renderable, 0x0000000C,
      :bgra8_unorm_storage, 0x0000000D,
      :float32_filterable, 0x0000000E,
      :float32_blendable, 0x0000000F,
      :clip_distances, 0x00000010,
      :dual_source_blending, 0x00000011,
      :subgroups, 0x00000012,
      :texture_formats_tier1, 0x00000013,
      :texture_formats_tier2, 0x00000014,
      :primitive_index, 0x00000015,
      :texture_component_swizzle, 0x00000016,
      # wgpu-native extensions from wgpu.h.
      :immediates, 0x00030001,
      :texture_adapter_specific_format_features, 0x00030002,
      :multi_draw_indirect_count, 0x00030004,
      :vertex_writable_storage, 0x00030005,
      :texture_binding_array, 0x00030006,
      :sampled_texture_and_storage_buffer_array_non_uniform_indexing, 0x00030007,
      :pipeline_statistics_query, 0x00030008,
      :storage_resource_binding_array, 0x00030009,
      :partially_bound_binding_array, 0x0003000A,
      :texture_format_16bit_norm, 0x0003000B,
      :texture_compression_astc_hdr, 0x0003000C,
      :mappable_primary_buffers, 0x0003000E,
      :buffer_binding_array, 0x0003000F,
      :storage_texture_array_non_uniform_indexing, 0x00030010,
      :address_mode_clamp_to_zero, 0x00030011,
      :address_mode_clamp_to_border, 0x00030012,
      :polygon_mode_line, 0x00030013,
      :polygon_mode_point, 0x00030014,
      :conservative_rasterization, 0x00030015,
      :clear_texture, 0x00030016,
      :multiview, 0x00030018,
      :vertex_attribute_64bit, 0x00030019,
      :texture_format_nv12, 0x0003001A,
      :ray_query, 0x0003001C,
      :shader_f64, 0x0003001D,
      :shader_i16, 0x0003001E,
      :shader_early_depth_test, 0x00030020,
      :subgroup, 0x00030021,
      :subgroup_vertex, 0x00030022,
      :subgroup_barrier, 0x00030023,
      :timestamp_query_inside_encoders, 0x00030024,
      :timestamp_query_inside_passes, 0x00030025,
      :shader_int64, 0x00030026,
      :shader_float32_atomic, 0x00030027,
      :texture_atomic, 0x00030028,
      :texture_format_p010, 0x00030029,
      :pipeline_cache, 0x0003002B,
      :shader_int64_atomic_min_max, 0x0003002C,
      :shader_int64_atomic_all_ops, 0x0003002D,
      :texture_int64_atomic, 0x00030030,
      :shader_barycentrics, 0x00030037,
      :selective_multiview, 0x00030038,
      :multisample_array, 0x0003003A,
      :cooperative_matrix, 0x0003003B,
      :shader_per_vertex, 0x0003003C,
      :shader_draw_index, 0x0003003D,
      :acceleration_structure_binding_array, 0x0003003E,
      :memory_decoration_coherent, 0x0003003F,
      :memory_decoration_volatile, 0x00030040
    )
  end
end
