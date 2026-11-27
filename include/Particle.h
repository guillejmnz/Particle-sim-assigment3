#pragma once

#include "raylib.h"

struct Particle
{
    Vector2 position = {};
    Vector2 velocity = {};
    float life = 0.0f;
    float radius = 0.0f;
    Color color = WHITE;
};
