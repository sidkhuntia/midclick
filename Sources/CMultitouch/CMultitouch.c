#include "CMultitouch.h"
#include <CoreFoundation/CoreFoundation.h>
#include <dlfcn.h>

typedef CFArrayRef (*CreateListFn)(void);
typedef void (*RegisterFn)(void *, MTFrameCallback);
typedef int (*StartFn)(void *, int);
typedef int (*StopFn)(void *);

static CreateListFn createList;
static RegisterFn registerCb, unregisterCb;
static StartFn startDevice;
static StopFn stopDevice;
static CFArrayRef devices;
static void *lib;

static bool load(void) {
    if (lib) return createList && registerCb && startDevice;
    lib = dlopen("/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport", RTLD_LAZY);
    if (!lib) return false;
    createList = (CreateListFn)dlsym(lib, "MTDeviceCreateList");
    registerCb = (RegisterFn)dlsym(lib, "MTRegisterContactFrameCallback");
    unregisterCb = (RegisterFn)dlsym(lib, "MTUnregisterContactFrameCallback");
    startDevice = (StartFn)dlsym(lib, "MTDeviceStart");
    stopDevice = (StopFn)dlsym(lib, "MTDeviceStop");
    return createList && registerCb && startDevice;
}

int mt_start(MTFrameCallback callback) {
    if (!load()) return 0;
    mt_stop();
    devices = createList();
    if (!devices) return 0;
    CFIndex n = CFArrayGetCount(devices);
    for (CFIndex i = 0; i < n; i++) {
        void *dev = (void *)CFArrayGetValueAtIndex(devices, i);
        registerCb(dev, callback);
        startDevice(dev, 0);
    }
    return (int)n;
}

void mt_stop(void) {
    if (!devices) return;
    CFIndex n = CFArrayGetCount(devices);
    for (CFIndex i = 0; i < n; i++) {
        void *dev = (void *)CFArrayGetValueAtIndex(devices, i);
        if (unregisterCb) unregisterCb(dev, NULL);
        if (stopDevice) stopDevice(dev);
    }
    CFRelease(devices);
    devices = NULL;
}
