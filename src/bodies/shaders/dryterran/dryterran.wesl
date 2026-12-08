import bevy_sprite_render::mesh2d::view_bindings::globals;
import bevy_sprite_render::mesh2d::vertex_output::VertexOutput;

import super::super::planet_common::{pixelize, spherify, tiled_fbm, rotate, dither, posterize, compute_circle_mask};

const MULTIPLE = 2.;

struct Params {
    pixels: f32,
    rotation: f32,
    light_origin: vec2<f32>,
    light_border_1: f32,
    light_border_2: f32,
    time_speed: f32,
    dither_size: f32,
    should_dither: u32,
    colors: array<vec4<f32>, 5>,
    num_colors: u32,
    size: f32,
    seed: f32,
    octaves: u32,
}

@group(constants::MATERIAL_BIND_GROUP) @binding(0) var<uniform> u_params: Params;


@fragment
fn fragment(in: VertexOutput) -> @location(0) vec4<f32> {
    let size = round(u_params.size);

    // pixelize uv
    let pixel_uv = pixelize(in.uv, u_params.pixels);

    let dith = dither(pixel_uv, in.uv, u_params.pixels);

    let a = compute_circle_mask(pixel_uv);

    if (a == 0.0) {
        discard;
    }

    // map to sphere
    let sphere_uv = spherify(pixel_uv);
    var light_distance = distance(sphere_uv, u_params.light_origin);

    // give planet a tilt
    let rotated_uv = rotate(sphere_uv, u_params.rotation);

    // noise
    let fbm_val = tiled_fbm(rotated_uv * size + vec2f(globals.time * u_params.time_speed, 0), u_params.octaves, u_params.seed, size, MULTIPLE);

    // remap light
    var light_distance_remapped = smoothstep(-0.3, 1.2, light_distance);
    let band1 = smoothstep(u_params.light_border_1 - 0.05, u_params.light_border_1 + 0.05, light_distance_remapped);
    let band2 = smoothstep(u_params.light_border_2 - 0.05, u_params.light_border_2 + 0.05, light_distance_remapped);
    light_distance_remapped *= mix(0.81, mix(0.9, 1.0, band2), band1);

    // Change magic numbers for different light strengths
    var light_strength = light_distance_remapped * pow(fbm_val, 0.8) * 3.5;

    // Apply dithering
    if (dith && u_params.should_dither == 1) {
       light_strength += 0.02;
       light_strength *= 1.05;
    }

    let col = u_params.colors[posterize(light_strength, u_params.num_colors)];
    return vec4f(col.rgb, a * col.a);
}

