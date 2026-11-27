#pragma once

#include "ParticleSystem.h"

class Application
{
public:
    Application();
    ~Application();

    Application(const Application&) = delete;
    Application& operator=(const Application&) = delete;

    void Run();

private:
    void ProcessInput();
    void Update(float deltaTime);
    void Draw() const;

    static constexpr int WindowWidth = 800;
    static constexpr int WindowHeight = 800;

    ParticleSystem particleSystem;
};
