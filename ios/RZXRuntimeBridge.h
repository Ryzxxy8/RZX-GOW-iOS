#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/* Returns the configured, app-owned save-data root, or nil on failure. */
FOUNDATION_EXPORT NSString * _Nullable RZXConfigureSaveDirectory(NSError **error);

NS_ASSUME_NONNULL_END
