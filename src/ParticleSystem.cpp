#include "ParticleSystem.h"
#include <cmath>

void ParticleSystem::EmitBurst(Vector2 position)
{
    Color burstColor = ColorFromHSV(
        static_cast<float>(GetRandomValue(0, 359)), 0.7f, 1.0f);

    for (int i = 0; i < ParticlesPerBurst; i++)
    {
        float angle = GetRandomValue(0, 359) * DEG2RAD;
        float speed = static_cast<float>(GetRandomValue(100, 300));

        Particle& particle = particles[nextParticle];
        particle.position = position;
        particle.velocity = {std::cos(angle) * speed, std::sin(angle) * speed};
        particle.life = Lifetime;
        particle.radius = static_cast<float>(GetRandomValue(3, 7));
        particle.color = burstColor;

        nextParticle = (nextParticle + 1) % MaxParticles;
    }
}

void ParticleSystem::Update(float deltaTime)
{
    for (Particle& particle : particles)
    {
        if (particle.life <= 0.0f)
            continue;

        particle.life -= deltaTime;

        if (particle.life <= 0.0f)
            continue;

        particle.velocity.y += Gravity * deltaTime;
        particle.position.x += particle.velocity.x * deltaTime;
        particle.position.y += particle.velocity.y * deltaTime;
    }
}

void ParticleSystem::Draw() const
{
    for (const Particle& particle : particles)
    {
        if (particle.life > 0.0f)
        {
            float alpha = particle.life / Lifetime;
            DrawCircleV(particle.position, particle.radius, Fade(particle.color, alpha));
        }
    }
}

void ParticleSystem::Clear()
{
    for (Particle& particle : particles)
        particle.life = 0.0f;

    nextParticle = 0;
}

int ParticleSystem::GetActiveCount() const
{
    int count = 0;

    for (const Particle& particle : particles)
    {
        if (particle.life > 0.0f)
            count++;
    }

    return count;
}

int ParticleSystem::GetCapacity() const
{
    return MaxParticles;
}
