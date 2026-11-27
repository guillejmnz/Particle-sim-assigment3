newoption {
    trigger = "raylib",
    value = "PATH",
    description = "Raylib directory containing include and lib folders"
}

local raylibPath = path.getabsolute(_OPTIONS["raylib"] or ".dependencies/raylib-6.2_win64_msvc16")

workspace "ParticleSimulation"
    configurations { "Debug", "Release" }
    platforms { "x64" }
    location "build"

project "ParticleSimulation"
    kind "ConsoleApp"
    language "C++"
    cppdialect "C++17"
    architecture "x86_64"
    staticruntime "Off"
    runtime "Release"
    targetdir "bin/%{cfg.buildcfg}"
    objdir "build/obj/%{cfg.buildcfg}"
    files { "include/**.h", "src/**.cpp" }
    includedirs { "include", raylibPath .. "/include" }
    libdirs { raylibPath .. "/lib" }
    links { "raylib" }

    filter "system:windows"
        systemversion "latest"
        defines { "_CRT_SECURE_NO_WARNINGS" }
        links { "opengl32", "gdi32", "winmm", "user32", "shell32" }

    filter "configurations:Debug"
        symbols "On"

    filter "configurations:Release"
        optimize "On"

    filter {}
