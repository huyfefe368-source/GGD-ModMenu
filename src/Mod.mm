#import <UIKit/UIKit.h>
#include <substrate.h>
#include <dlfcn.h>

// IL2CPP runtime helpers (common pattern)
typedef void* (*il2cpp_domain_get_t)();
typedef void* (*il2cpp_thread_attach_t)(void*);
typedef void* (*il2cpp_class_from_name_t)(void*, const char*, const char*);
typedef void* (*il2cpp_class_get_method_from_name_t)(void*, const char*, int);
typedef void* (*il2cpp_runtime_invoke_t)(void*, void*, void**, void**);

static il2cpp_domain_get_t il2cpp_domain_get;
static il2cpp_thread_attach_t il2cpp_thread_attach;
static il2cpp_class_from_name_t il2cpp_class_from_name;
static il2cpp_class_get_method_from_name_t il2cpp_class_get_method_from_name;
static il2cpp_runtime_invoke_t il2cpp_runtime_invoke;

// Feature toggles
static bool speedEnabled = false;
static float speedMul = 2.5f;
static bool noclip = false;
static bool fullMap = false;
static bool esp = false;
static bool roleReveal = false;
static bool noKillCD = false;
static bool godMode = false;
static bool invisible = false;
static bool autoTask = false;

// Simple menu
@interface ModMenu : UIView
@end

@implementation ModMenu
- (instancetype)init {
    self = [super initWithFrame:CGRectMake(20, 100, 280, 400)];
    self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.85];
    self.layer.cornerRadius = 12;
    // Add switches here in real build (omitted for length)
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
}

static void ApplyFeatures() {
    if (!il2cpp_domain_get) return;
    void* domain = il2cpp_domain_get();
    void* thread = il2cpp_thread_attach(domain);
    (void)thread;

    // Example: find PlayerMovement or similar and patch speed
    // Real names need dump; this is the pattern
    void* klass = il2cpp_class_from_name(domain, "", "PlayerController");
    if (klass && speedEnabled) {
        void* method = il2cpp_class_get_method_from_name(klass, "set_speed", 1);
        // invoke or hook
    }

    // Full map: set vision radius max or disable fog component
    if (fullMap) {
        // typical: FogOfWar.SetVisible or Camera.farClipPlane
    }

    // ESP / role reveal: iterate players, read role field, draw or log
    if (esp || roleReveal) {
        // use GameObject.FindObjectsOfType or player list
    }

    // Anti: common checks often in AntiCheat class, return early
}

%ctor {
    LoadIL2CPP();
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        ApplyFeatures();
        // Show menu
        UIWindow* win = [UIApplication sharedApplication].keyWindow;
        if (win) {
            ModMenu* menu = [[ModMenu alloc] init];
            [win addSubview:menu];
        }
    });
}
