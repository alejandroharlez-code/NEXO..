#include "NexoLokuMenu.h"
#include "NexoLokuTheme.h"

namespace {
bool g_menuOpen = true;
bool g_featureA = true;
bool g_featureB = false;
bool g_featureC = false;
bool g_optionOne = false;
bool g_optionTwo = false;
bool g_optionThree = true;
float g_amount = 2.0f;
int g_tab = 0;
const char *kTabs[] = {"Home", "Profile", "Tools", "Map", "Garage", "Visuals", "Misc", "Settings", "Credits"};
}

extern "C" void NexoLoku_ApplyTheme(void) {
    NexoLoku::ApplyTheme();
}

extern "C" void NexoLoku_RenderFrame(void) {
    if (g_menuOpen && NexoLoku::BeginMenu(&g_menuOpen)) {
        NexoLoku::Sidebar(&g_tab, kTabs, sizeof(kTabs) / sizeof(kTabs[0]));
        ImGui::SameLine();
        if (NexoLoku::BeginContent()) {
            if (NexoLoku::BeginCard("Main Options", 1)) {
                NexoLoku::ToggleRow("Feature A", &g_featureA);
                NexoLoku::ToggleRow("Feature B", &g_featureB);
                NexoLoku::ToggleRow("Feature C", &g_featureC);
                NexoLoku::SliderRow("Amount", &g_amount, 0.0f, 4.0f);
                NexoLoku::EndCard();
            }
            if (NexoLoku::BeginCard("Visual Options", 5)) {
                NexoLoku::ToggleRow("Option One", &g_optionOne);
                NexoLoku::ToggleRow("Option Two", &g_optionTwo);
                NexoLoku::ToggleRow("Option Three", &g_optionThree);
                NexoLoku::EndCard();
            }
            NexoLoku::EndContent();
        }
        NexoLoku::EndMenu();
    }

    constexpr float logoSize = 62.0f;
    const ImVec2 displaySize = ImGui::GetIO().DisplaySize;
    const float maxX = displaySize.x > logoSize ? displaySize.x - logoSize : 0.0f;
    const float maxY = displaySize.y > logoSize ? displaySize.y - logoSize : 0.0f;
    const ImVec2 logoPos(24.0f < maxX ? 24.0f : maxX, 120.0f < maxY ? 120.0f : maxY);
    NexoLoku::LogoButton(&g_menuOpen, logoSize, logoPos);
}
