#import <Foundation/Foundation.h>
#import <Intents/Intents.h>
#import <objc/runtime.h>

static INSiriAuthorizationStatus hooked_siriAuthorizationStatus(id self, SEL _cmd) {
    return INSiriAuthorizationStatusAuthorized;
}

static void hooked_requestSiriAuthorization(id self, SEL _cmd, void (^handler)(INSiriAuthorizationStatus status)) {
    if (handler) {
        handler(INSiriAuthorizationStatusAuthorized);
    }
}

__attribute__((constructor))
static void initFixSiri(void) {
    Class metaClass = objc_getMetaClass("INPreferences");
    if (metaClass) {
        Method m1 = class_getClassMethod(metaClass, @selector(siriAuthorizationStatus));
        if (m1) {
            method_setImplementation(m1, (IMP)hooked_siriAuthorizationStatus);
        }
        Method m2 = class_getClassMethod(metaClass, @selector(requestSiriAuthorization:));
        if (m2) {
            method_setImplementation(m2, (IMP)hooked_requestSiriAuthorization);
        }
    }
}
