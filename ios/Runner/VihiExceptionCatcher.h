#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Bridges Objective-C @try/@catch into Swift, which cannot catch NSException.
/// AVFoundation raises NSInvalidArgumentException for precondition violations
/// (e.g. setting videoMirrored while automaticallyAdjustsVideoMirroring is YES);
/// without this, such a throw aborts the process with SIGABRT.
@interface VihiExceptionCatcher : NSObject

/// Runs `block`, converting any raised NSException into an NSError. The
/// BOOL-return + NSError** pair imports into Swift as `try ...run(block)`.
+ (BOOL)run:(NS_NOESCAPE void (^)(void))block error:(NSError * _Nullable * _Nullable)error;

@end

NS_ASSUME_NONNULL_END
