import bevy_sprite_render::mesh2d::view_bindings::globals;
import bevy_sprite_render::mesh2d::vertex_output::VertexOutput;

import super::super::planet_common::{tiled_fbm, spherify, rotate, pixelize, compute_circle_mask};

const MULTIPLE = 2.0;

struct Params {
    pixels: f32,
    rotation: f32,
    light_origin: vec2<f32>,
    time_speed: f32,
    light_border_1: f32,
    light_border_2: f32,
    land_cutoff: f32,
    colors: array<vec4<f32>, 4>,
    size: f32,
    seed: f32,
    octaves: u32,
}

@group(constants::MATERIAL_BIND_GROUP) @binding(0) var<uniform> u_params: Params;


@fragment
fn fragment(in: VertexOutput) -> @location(0) vec4<f32> {
    let pixel_uv = pixelize(in.uv, u_params.pixels);

    var d_light = distance(pixel_uv, u_params.light_origin);

    let a = compute_circle_mask(pixel_uv);

    if (a == 0.0) {
        discard;
    }

    let rotated_uv = rotate(pixel_uv, u_params.rotation);

    var sphere_uv = spherify(rotated_uv);

    let base_fbm_uv = sphere_uv * u_params.size + vec2f(globals.time * u_params.time_speed, 0.);

    // use multiple fbm's at different places so we can determine what color land gets
    let fbm1 = tiled_fbm(base_fbm_uv, u_params.octaves, u_params.seed, u_params.size, MULTIPLE);
    var fbm2 = tiled_fbm(base_fbm_uv - u_params.light_origin * fbm1, u_params.octaves, u_params.seed, u_params.size, MULTIPLE);
    var fbm3 = tiled_fbm(base_fbm_uv - u_params.light_origin * 1.5 * fbm1, u_params.octaves, u_params.seed, u_params.size, MULTIPLE);
    var fbm4 = tiled_fbm(base_fbm_uv - u_params.light_origin * 2.0 * fbm1, u_params.octaves, u_params.seed, u_params.size, MULTIPLE);

    // lots of magic numbers here
    // you can mess with them, it changes the color distribution
    if (d_light < u_params.light_border_1) {
        fbm4 *= 0.9;
    } else {
        fbm2 *= 1.05;
        fbm3 *= 1.05;
        fbm4 *= 1.05;
    }
    if (d_light > u_params.light_border_2) {
        fbm2 *= 1.3;
        fbm3 *= 1.4;
        fbm4 *= 1.8;
    }

    // increase contrast on d_light
    d_light = pow(d_light, 2.0) * 0.1;

    var level: u32;
    if (fbm2 + d_light < fbm1) {
        level = 0;
    } else if (fbm3 + d_light < fbm1 * 1.0) {
        level = 1;
    } else if (fbm4 + d_light < fbm1 * 1.5) {
        level = 2;
    } else {
        level = 3;
    }
    let col = u_params.colors[level];

    let land_mask = step(u_params.land_cutoff, fbm1);
    if (land_mask == 0. || a == 0.) {
        discard;
    }
    return col;
}
