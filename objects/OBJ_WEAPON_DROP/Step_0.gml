if (pickup_delay > 0) pickup_delay--;

if (ttl > 0) {
    ttl--;
    if (ttl <= 0) instance_destroy();
}
