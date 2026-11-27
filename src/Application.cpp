#include "Application.h"

Application::Application()
{
    InitWindow(WindowWidth, WindowHeight, "Particle Simulation");
    SetTargetFPS(60);
}

Application::~Application()
{
    CloseWindow();
}

void Application::Run()
{
    while (!WindowShouldClose())
    {
        float deltaTime = GetFrameTime();
        ProcessInput();
        Update(deltaTime);
        Draw();
    }
}

void Application::ProcessInput()
{
    if (IsMouseButtonPressed(MOUSE_BUTTON_LEFT))
        particleSystem.EmitBurst(GetMousePosition());

    if (IsKeyPressed(KEY_C))
        particleSystem.Clear();
}

void Application::Update(float deltaTime)
{
    particleSystem.Update(deltaTime);
}

void Application::Draw() const
{
    BeginDrawing();
    ClearBackground(Color{20, 22, 30, 255});

    particleSystem.Draw();

    DrawText("PARTICLE SIMULATION", 20, 20, 26, RAYWHITE);
    DrawText("Left click: burst   |   C: clear   |   Esc: exit", 20, 56, 18, LIGHTGRAY);
    DrawText(TextFormat("Active particles: %i / %i",
                       particleSystem.GetActiveCount(), particleSystem.GetCapacity()),
             20, 84, 18, LIGHTGRAY);
    DrawFPS(20, WindowHeight - 30);

    EndDrawing();
}
