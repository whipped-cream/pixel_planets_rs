use bevy::asset::embedded_asset;
use bevy::prelude::*;
use bevy::shader::load_shader_library;

pub mod bodies;

pub use bodies::{
    terran, martian, islands, noatmosphere, stormygasgiant, bandedgasgiant,
    iceworld, lavaworld, asteroid, blackhole, galaxy, star,
    PixelPlanet, BodyType
};

pub struct PixelPlanetsPlugin;
impl Plugin for PixelPlanetsPlugin {
    fn build(&self, app: &mut App) {
        info!("Building PixelPlanetsPlugin");

        load_shader_library!(app, "bodies/shaders/planet_common.wesl");
        embedded_asset!(app, "bodies/shaders/asteroid/asteroid.wesl");
        embedded_asset!(app, "bodies/shaders/blackhole/accretiondisk.wesl");
        embedded_asset!(app, "bodies/shaders/blackhole/shadow.wesl");
        embedded_asset!(app, "bodies/shaders/dryterran/dryterran.wesl");
        embedded_asset!(app, "bodies/shaders/galaxy/galaxy.wesl");
        embedded_asset!(app, "bodies/shaders/gasplanet/base.wesl");
        embedded_asset!(app, "bodies/shaders/gasplanet/ring.wesl");
        embedded_asset!(app, "bodies/shaders/iceworld/lakes.wesl");
        embedded_asset!(app, "bodies/shaders/landmasses/clouds.wesl");
        embedded_asset!(app, "bodies/shaders/landmasses/landmass.wesl");
        embedded_asset!(app, "bodies/shaders/landmasses/planetunder.wesl");
        embedded_asset!(app, "bodies/shaders/lavaworld/rivers.wesl");
        embedded_asset!(app, "bodies/shaders/noatmosphere/craters.wesl");
        embedded_asset!(app, "bodies/shaders/noatmosphere/surface.wesl");
        embedded_asset!(app, "bodies/shaders/rivers/rivers.wesl");
        embedded_asset!(app, "bodies/shaders/star/blobs.wesl");
        embedded_asset!(app, "bodies/shaders/star/body.wesl");
        embedded_asset!(app, "bodies/shaders/star/flares.wesl");

        terran::build(app);
        martian::build(app);
        islands::build(app);
        noatmosphere::build(app);
        stormygasgiant::build(app);
        bandedgasgiant::build(app);
        iceworld::build(app);
        lavaworld::build(app);
        asteroid::build(app);
        blackhole::build(app);
        galaxy::build(app);
        star::build(app);
    }
}

#[cfg(test)]
mod tests {
    use bevy::{
        prelude::*, reflect::TypePath, render::render_resource::AsBindGroup, shader::ShaderRef,
    };
    use bevy::sprite_render::{Material2d, Material2dPlugin};
    use super::*;

    // #[test]
    // fn it_works() {
    //     let result = add(2, 2);
    //     assert_eq!(result, 4);
    // }




}
