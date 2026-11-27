#pragma once

#include "Particle.h"
#include <array>

class ParticleSystem
{
public:
    void EmitBurst(Vector2 position);
    void Update(float deltaTime);
    void Draw() const;
    void Clear();

    int GetActiveCount() const;
    int GetCapacity() const;

private:
    static constexpr int MaxParticles = 1000;
    static constexpr int ParticlesPerBurst = 80;
    static constexpr float Lifetime = 2.0f;
    static constexpr float Gravity = 350.0f;

    std::array<Particle, MaxParticles> particles = {};
    int nextParticle = 0;
};
