//----------------------------------------------------------------------------------------------------------------------
//	NSMenu+C++.h			©2023 Stevo Brock		All rights reserved.
//----------------------------------------------------------------------------------------------------------------------

#include "CString.h"

#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

//----------------------------------------------------------------------------------------------------------------------
// MARK: NSMenu extension

@interface NSMenu (Cpp)

// MARK: Instance methods

- (void) addItemWithString:(const CString&) string menu:(NSMenu*) menu;
- (void) addItemWithString:(const CString&) string proc:(void (^)(NSMenuItem* menuItem)) proc;

@end

NS_ASSUME_NONNULL_END
