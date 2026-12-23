#include "NexoLokuMenu.h"
#include "NexoLokuTheme.h"

#include <cstring>
#import <UIKit/UIKit.h>
#include <mutex>
#include <mach/mach_time.h>

namespace {
std::mutex licenseLock;
bool pending = false;
bool accepted = false;
double checkedAt = 0;
NSString *sessionKey = nil;
char inputKey[257] = {};
const char *message = "Entrez votre cle NEXO";

double elapsedSeconds() {
    mach_timebase_info_data_t info;
    mach_timebase_info(&info);
    return double(mach_continuous_time()) * info.numer / info.denom / 1e9;
}

// Called with licenseLock held. Only one request may be in flight.
void verifyKey(NSString *key) {
    pending = true;
    message = "Verification...";
    NSURL *url = [NSURL URLWithString:@"https://nexoscript-api.jthn4dv2gp.workers.dev/verify"];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url
        cachePolicy:NSURLRequestReloadIgnoringLocalCacheData timeoutInterval:10];
    request.HTTPMethod = @"POST";
    request.HTTPShouldHandleCookies = NO;
    [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    request.HTTPBody = [NSJSONSerialization dataWithJSONObject:@{@"key":key} options:0 error:nil];
    double started = elapsedSeconds();
    [[[NSURLSession sharedSession] dataTaskWithRequest:request
        completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            bool ok = !error && [response isKindOfClass:[NSHTTPURLResponse class]]
                && [(NSHTTPURLResponse *)response statusCode] == 200
                && [response.URL isEqual:url] && data.length > 0;
            id json = ok ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
            id valid = [json isKindOfClass:[NSDictionary class]] ? [json objectForKey:@"valid"] : nil;
            std::lock_guard<std::mutex> guard(licenseLock);
            pending = false;
            checkedAt = elapsedSeconds();
            accepted = valid == (__bridge id)kCFBooleanTrue && checkedAt - started <= 10;
            sessionKey = accepted ? key : nil;
            message = valid == (__bridge id)kCFBooleanFalse ? "Cle refusee" : "Verification impossible";
        }] resume];
}

bool licenseReady() {
    std::lock_guard<std::mutex> guard(licenseLock);
    if (accepted && elapsedSeconds() - checkedAt >= 30 && !pending)
        verifyKey(sessionKey);
    if (accepted && elapsedSeconds() - checkedAt < 40) return true;
    accepted = false;
    if (ImGui::Begin("NEXO - Licence", nullptr, ImGuiWindowFlags_AlwaysAutoResize)) {
        ImGui::TextUnformatted(message);
        if (!pending) {
            ImGui::InputText("Cle", inputKey, sizeof(inputKey), ImGuiInputTextFlags_Password);
            if (ImGui::Button("Coller") && [NSThread isMainThread]) {
                NSString *pasted = [UIPasteboard.generalPasteboard.string
                    stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
                memset(inputKey, 0, sizeof(inputKey));
                if (!pasted || ![pasted getCString:inputKey maxLength:sizeof(inputKey) encoding:NSUTF8StringEncoding])
                    memset(inputKey, 0, sizeof(inputKey));
            }
            ImGui::SameLine();
            if (ImGui::Button("Valider")) {
                NSString *key = [[NSString stringWithUTF8String:inputKey]
                    stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
                memset(inputKey, 0, sizeof(inputKey));
                if (key.length) verifyKey(key);
                else message = "Cle vide ou incorrecte";
            }
        }
    }
    ImGui::End();
    return false;
}
}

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
    if (!licenseReady()) {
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
