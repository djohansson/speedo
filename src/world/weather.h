#pragma once

// the world's weather (docs/ocean-plan.md, step 10): what the server and the client simulate alike. cpu only
namespace world::weather
{

// the wind (Scene::Settings::windSpeed and windDirection; the Environment window's Wind, SPEEDO_WIND and
// SPEEDO_WIND_DIRECTION): its speed 10 m over the ground or the sea (m/s) and the direction it blows toward (degrees from +x
// toward +z, the scene's). one wind for all it moves: the clouds' drift, the fog's banks' and the ocean's waves (aloft it
// blows harder and turns: one for now, the user's call), by default a fresh breeze (Beaufort 5) toward +x (the user's picks)
constexpr float kDefaultWindSpeed = 10.0F;
constexpr float kDefaultWindDirection = 0.0F;

} // namespace world::weather
