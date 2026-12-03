#import "RZXRuntimeBridge.h"

#include <string.h>

extern "C" void rt_io_set_ms0(const char *dir);
extern "C" const char *rt_io_ms0(void);

static NSString * const RZXRuntimeBridgeErrorDomain = @"net.rzxxy.gow.runtime-bridge";

static NSError *RZXBridgeError(NSInteger code, NSString *message) {
    return [NSError errorWithDomain:RZXRuntimeBridgeErrorDomain
                               code:code
                           userInfo:@{ NSLocalizedDescriptionKey: message }];
}

NSString *RZXConfigureSaveDirectory(NSError **error) {
    @autoreleasepool {
        NSFileManager *fm = [NSFileManager defaultManager];
        NSURL *applicationSupport = [fm URLForDirectory:NSApplicationSupportDirectory
                                               inDomain:NSUserDomainMask
                                      appropriateForURL:nil
                                                 create:YES
                                                  error:error];
        if (!applicationSupport) return nil;

        NSURL *saveRoot = [[applicationSupport URLByAppendingPathComponent:@"RZX-GOW-iOS" isDirectory:YES]
                           URLByAppendingPathComponent:@"ms0" isDirectory:YES];
        if (![fm createDirectoryAtURL:saveRoot
          withIntermediateDirectories:YES
                           attributes:nil
                                error:error]) {
            return nil;
        }

        const char *filesystemPath = saveRoot.fileSystemRepresentation;
        if (!filesystemPath || strlen(filesystemPath) >= 512) {
            if (error) *error = RZXBridgeError(1, @"The iOS save-data path is too long for the runtime.");
            return nil;
        }

        rt_io_set_ms0(filesystemPath);
        const char *configuredPath = rt_io_ms0();
        if (!configuredPath || strcmp(configuredPath, filesystemPath) != 0) {
            if (error) *error = RZXBridgeError(2, @"The runtime did not accept the iOS save-data directory.");
            return nil;
        }

        return saveRoot.path;
    }
}
