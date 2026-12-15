var dt = clamp(delta_time * 0.000001, 0, 0.05);

if (flicker_speed > 0) {
    flicker_t += dt * flicker_speed;
    var flicker = sin(flicker_t * 7.3) * flicker_amount +
                  sin(flicker_t * 13.7) * (flicker_amount * 0.5);
    current_intensity = clamp(light_intensity + flicker, 0.0, 2.0);
}