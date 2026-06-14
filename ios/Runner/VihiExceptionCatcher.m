#import "VihiExceptionCatcher.h"

@implementation VihiExceptionCatcher

+ (BOOL)run:(NS_NOESCAPE void (^)(void))block error:(NSError * _Nullable * _Nullable)error {
  @try {
    block();
    return YES;
  } @catch (NSException *exception) {
    if (error) {
      NSMutableDictionary *userInfo = [NSMutableDictionary dictionary];
      if (exception.name) {
        userInfo[@"ExceptionName"] = exception.name;
      }
      if (exception.reason) {
        userInfo[NSLocalizedDescriptionKey] = exception.reason;
      }
      if (exception.userInfo) {
        [userInfo addEntriesFromDictionary:exception.userInfo];
      }
      *error = [NSError errorWithDomain:@"com.neosenth.vihi.ObjCException"
                                   code:0
                               userInfo:userInfo];
    }
    return NO;
  }
}

@end
