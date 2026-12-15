//----------------------------------------------------------------------------------------------------------------------
//	NSMenu+C++.mm			©2023 Stevo Brock		All rights reserved.
//----------------------------------------------------------------------------------------------------------------------

#import "NSMenu+C++.h"

#import <objc/runtime.h>

//----------------------------------------------------------------------------------------------------------------------
// MARK: Local data

static	void*	sProcTargetKey = &sProcTargetKey;

//----------------------------------------------------------------------------------------------------------------------
// MARK: - AKTMenuItemProcTarget

@interface AKTMenuItemProcTarget : NSObject

// MARK: Properties

@property (nonatomic, strong)	void	(^proc)(NSMenuItem* menuItem);

@end

@implementation AKTMenuItemProcTarget

// MARK: Instance methods

//----------------------------------------------------------------------------------------------------------------------
- (void) callProc:(NSMenuItem*) menuItem
{
	// Call proc
	self.proc(menuItem);
}

@end

//----------------------------------------------------------------------------------------------------------------------
//----------------------------------------------------------------------------------------------------------------------
// MARK: - NSMenu extension

@implementation NSMenu (Cpp)

// MARK: Instance methods

//----------------------------------------------------------------------------------------------------------------------
- (void) addItemWithString:(const CString&) string menu:(NSMenu*) menu
{
	// Setup
	NSMenuItem*	menuItem =
						[[NSMenuItem alloc] initWithTitle:(__bridge NSString*) string.getOSString() action:nil
								keyEquivalent:@""];
	menuItem.submenu = menu;

	// Add item
	[self addItem:menuItem];
}

//----------------------------------------------------------------------------------------------------------------------
- (void) addItemWithString:(const CString&) string proc:(void (^)(NSMenuItem* menuItem)) proc
{
	// Setup
	AKTMenuItemProcTarget*	menuItemProcTarget = [[AKTMenuItemProcTarget alloc] init];
	menuItemProcTarget.proc = proc;

	NSMenuItem*	menuItem =
						[[NSMenuItem alloc] initWithTitle:(__bridge NSString*) string.getOSString()
								action:@selector(callProc:) keyEquivalent:@""];
	menuItem.target = menuItemProcTarget;

	// Store
	objc_setAssociatedObject(menuItem, sProcTargetKey, menuItemProcTarget, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

	// Add item
	[self addItem:menuItem];
}

@end
