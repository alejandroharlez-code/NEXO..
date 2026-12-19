# NexoLoku ImGui menu dylib

This iOS ARM64 dylib exports `NexoLoku_ApplyTheme()` and
`NexoLoku_RenderFrame()` for a host that already owns a Dear ImGui context and
renderer. Call `NexoLoku_ApplyTheme()` once after creating the host context,
then call `NexoLoku_RenderFrame()` between `ImGui::NewFrame()` and
`ImGui::Render()` on each frame. The host must provide compatible Dear ImGui
symbols and handle rendering/input; this library does not install hooks or
provide a renderer.
