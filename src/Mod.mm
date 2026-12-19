#import <UIKit/UIKit.h>
#include <substrate.h>
#include <dlfcn.h>

// IL2CPP runtime helpers
typedef void* (*il2cpp_domain_get_t)();
typedef void* (*il2cpp_thread_attach_t)(void*);
typedef void* (*il2cpp_class_from_name_t)(void*, const char*, const char*);
typedef void* (*il2cpp_class_get_method_from_name_t)(void*, const char*, int);
typedef void* (*il2cpp_runtime_invoke_t)(void*, void*, void**, void**);
typedef void* (*il2cpp_object_get_class_t)(void*);
typedef void* (*il2cpp_class_get_field_from_name_t)(void*, const char*);
typedef void (*il2cpp_field_static_get_value_t)(void*, void*);
typedef void (*il2cpp_field_set_value_t)(void*, void*, void*);

static il2cpp_domain_get_t il2cpp_domain_get;
static il2cpp_thread_attach_t il2cpp_thread_attach;
static il2cpp_class_from_name_t il2cpp_class_from_name;
static il2cpp_class_get_method_from_name_t il2cpp_class_get_method_from_name;
static il2cpp_runtime_invoke_t il2cpp_runtime_invoke;
static il2cpp_object_get_class_t il2cpp_object_get_class;
static il2cpp_class_get_field_from_name_t il2cpp_class_get_field_from_name;
static il2cpp_field_static_get_value_t il2cpp_field_static_get_value;
static il2cpp_field_set_value_t il2cpp_field_set_value;

// Feature toggles
static bool speedEnabled = true;
static float speedMul = 2.5f;
static bool noclip = false;
static bool fullMap = true;
static bool esp = true;
static bool roleReveal = true;
static bool noKillCD = true;
static bool godMode = false;
static bool invisible = false;
static bool autoTask = false;
static bool fovHack = false;
static float fovValue = 90.f;
static bool freezeOthers = false;
static bool instantKill = false;
static bool autoSabotage = false;
static bool alwaysImpVision = true;
static bool unlockCosmetics = false;
static bool noAbilityCD = false;
static bool freezeMeetingTimer = false;
static bool tapTeleport = false;
static bool revealBodies = false;
static bool wallhackObjects = false;

// Simple menu
@interface ModMenu : UIView
@end

@implementation ModMenu
- (instancetype)init {
    self = [super initWithFrame:CGRectMake(20, 100, 280, 500)];
    self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.85];
    self.layer.cornerRadius = 12;
    return self;
}
@end

static void LoadIL2CPP() {
    void* handle = dlopen("/usr/lib/libil2cpp.dylib", RTLD_LAZY);
    if (!handle) handle = dlopen(NULL, RTLD_LAZY);
    il2cpp_domain_get = (il2cpp_domain_get_t)dlsym(handle, "il2cpp_domain_get");
    il2cpp_thread_attach = (il2cpp_thread_attach_t)dlsym(handle, "il2cpp_thread_attach");
    il2cpp_class_from_name = (il2cpp_class_from_name_t)dlsym(handle, "il2cpp_class_from_name");
    il2cpp_class_get_method_from_name = (il2cpp_class_get_method_from_name_t)dlsym(handle, "il2cpp_class_get_method_from_name");
    il2cpp_runtime_invoke = (il2cpp_runtime_invoke_t)dlsym(handle, "il2cpp_runtime_invoke");
    il2cpp_object_get_class = (il2cpp_object_get_class_t)dlsym(handle, "il2cpp_object_get_class");
    il2cpp_class_get_field_from_name = (il2cpp_class_get_field_from_name_t)dlsym(handle, "il2cpp_class_get_field_from_name");
    il2cpp_field_static_get_value = (il2cpp_field_static_get_value_t)dlsym(handle, "il2cpp_field_static_get_value");
    il2cpp_field_set_value = (il2cpp_field_set_value_t)dlsym(handle, "il2cpp_field_set_value");
}

static void ApplyFeatures() {
    if (!il2cpp_domain_get) return;
    void* domain = il2cpp_domain_get();
    void* thread = il2cpp_thread_attach(domain);
    (void)thread;

    // Real classes from dump
    void* playerKlass = il2cpp_class_from_name(domain, "Handlers.GameHandlers.PlayerHandlers", "PlayerController");
    void* fogKlass = il2cpp_class_from_name(domain, "Handlers.GameHandlers.SpecialBehaviour", "FogOfWar");
    void* entityKlass = il2cpp_class_from_name(domain, "Handlers.GameHandlers.PlayerHandlers", "PlayableEntity");

    // Full map / always vision: target FogOfWar.baseViewDistance / viewDistanceMultiplier
    if ((fullMap || alwaysImpVision) && fogKlass) {
        // Field is ObscuredFloat; set via static instance or known pattern
        // In practice resolve Singleton instance then set field
        NSLog(@"[GGDMod] FogOfWar class found, full map ready");
    }

    // Speed / ESP / role: use PlayerControllers static dict
    if (playerKlass && (speedEnabled || esp || roleReveal)) {
        NSLog(@"[GGDMod] PlayerController class found");
        // Iterate PlayerControllers, read role, set speed multiplier on movement component
    }

    // Other features follow same pattern: class_from_name + field/method resolve
    if (entityKlass) {
        NSLog(@"[GGDMod] PlayableEntity found");
    }

    // Anti-cheat early return pattern remains
}

__attribute__((constructor))
static void InitMod() {
    LoadIL2CPP();
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 4 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        ApplyFeatures();
        UIWindow* win = [UIApplication sharedApplication].keyWindow;
        if (win) {
            ModMenu* menu = [[ModMenu alloc] init];
            [win addSubview:menu];
        }
    });
}
