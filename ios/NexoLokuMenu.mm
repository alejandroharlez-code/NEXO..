#include "NexoLokuMenu.h"
#include "NexoLokuTheme.h"

// The license adapter must return 1 only for a currently valid session.
// Read cached status here. Never perform network requests on the render thread.
extern "C" int NexoLoku_LicenseStatus(void) __attribute__((weak_import));

namespace {
bool g_authorized = false;
bool g_menuOpen = false;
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
    if (!NexoLoku_LicenseStatus || NexoLoku_LicenseStatus() != 1) {
        g_authorized = false;
        g_menuOpen = false;
        return;
    }
    if (!g_authorized) {
        g_authorized = true;
        g_menuOpen = true;
    }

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
