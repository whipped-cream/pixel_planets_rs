import bevy_sprite_render::mesh2d::view_bindings::globals;
import bevy_sprite_render::mesh2d::vertex_output::VertexOutput;

import super::super::planet_common::{pixelize, spherify, tiled_fbm, rotate, dither, compute_circle_mask};


const MULTIPLE = 2.0;

struct Params {
    pixels: f32,
    rotation: f32,
    light_origin: vec2<f32>,
    time_speed: f32,
    dither_size: f32,
    should_dither: u32,
    light_border_1: f32,
    light_border_2: f32,
    river_cutoff: f32,
    colors: array<vec4<f32>, 6>,
    size: f32,
    seed: f32,
    octaves: u32,
}

// Uniforms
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
    var d_light = distance(sphere_uv, u_params.light_origin);

    // give planet a tilt
    let rotated_uv = rotate(sphere_uv, u_params.rotation);

    // some scrolling noise for landmasses
    let base_fbm_uv = rotated_uv * size + vec2f(globals.time * u_params.time_speed, 0.);

    // use multiple fbm's at different places so we can determine what color land gets
    let fbm1 = tiled_fbm(base_fbm_uv, u_params.octaves, u_params.seed, size, MULTIPLE);
    var fbm2 = tiled_fbm(base_fbm_uv - u_params.light_origin * fbm1, u_params.octaves, u_params.seed, size, MULTIPLE);
    var fbm3 = tiled_fbm(base_fbm_uv - u_params.light_origin * 1.5 * fbm1, u_params.octaves, u_params.seed, size, MULTIPLE);
    var fbm4 = tiled_fbm(base_fbm_uv - u_params.light_origin * 2.0 * fbm1, u_params.octaves, u_params.seed, size, MULTIPLE);

    let river_fbm = step(u_params.river_cutoff, tiled_fbm(base_fbm_uv + fbm1 * 6.0, u_params.octaves, u_params.seed, size, MULTIPLE));

    // size of edge in which colors should be dithered
    let dither_border = (1.0 / u_params.pixels) * u_params.dither_size;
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

        if (d_light < u_params.light_border_2 + dither_border) {
            if (dith || !(u_params.should_dither == 1)) {
                fbm4 *= 0.5;
            }
        }
    }

    // increase contrast on d_light
    d_light = pow(d_light, 2.0) * 0.4;

    var level: u32;
    if (river_fbm < fbm1 * 0.5) {
        if (fbm4 + d_light < fbm1 * 1.5) {
            level = 4;
        } else {
            level = 5;
        }
    } else if (fbm2 + d_light < fbm1) {
        level = 0;
    } else if (fbm3 + d_light < fbm1 * 1.0) {
        level = 1;
    } else if (fbm4 + d_light < fbm1 * 1.5) {
        level = 2;
    } else {
        level = 3;
    }
    let col = u_params.colors[level];

    return vec4f(col.rgb, a * col.a);
}

