//----------------------------------------------------------------------------------------------------------------------
//	NSViewController+C++.mm			©2021 Stevo Brock	All rights reserved.
//----------------------------------------------------------------------------------------------------------------------

#import "NSViewController+C++.h"

#import "AKTProgressViewController+C++.h"

#import <objc/runtime.h>

//----------------------------------------------------------------------------------------------------------------------
// MARK: Local proc declarations

static	void	sHandleNotification(const CString& notificationName, const OR<CNotificationCenter::Sender>& sender,
						const CDictionary& info, void* userData);

//----------------------------------------------------------------------------------------------------------------------
//----------------------------------------------------------------------------------------------------------------------
// MARK: - NSViewControllerNotificationObserver

@interface NSViewControllerNotificationObserver : NSObject

// MARK: Properties

@property (nonatomic, assign)	CNotificationCenter*				notificationCenter;
@property (nonatomic, copy)		NSViewControllerNotificationProc	notificationProc;

@end

@implementation NSViewControllerNotificationObserver

//----------------------------------------------------------------------------------------------------------------------
- (instancetype) initWithNotificationCenter:(CNotificationCenter&) notificationCenter
		notificationName:(const CString&) notificationName
		sender:(const OR<const CNotificationCenter::Sender>&) sender
		notificationProc:(NSViewControllerNotificationProc) notificationProc
//----------------------------------------------------------------------------------------------------------------------
{
	if (self = [super init]) {
		// Store
		self.notificationCenter = &notificationCenter;
		self.notificationProc = notificationProc;

		// Register
		CNotificationCenter::Observer	observer((__bridge void*) self, sHandleNotification, (__bridge void*) self);
		if (sender.hasReference())
			// Have sender
			notificationCenter.registerObserver(notificationName, *sender, observer);
		else
			// Don't have sender
			notificationCenter.registerObserver(notificationName, observer);
	}

	return self;
}

//----------------------------------------------------------------------------------------------------------------------
- (void) dealloc
//----------------------------------------------------------------------------------------------------------------------
{
	// Unregister
	self.notificationCenter->unregisterObserver((__bridge void*) self);
}

@end

//----------------------------------------------------------------------------------------------------------------------
//----------------------------------------------------------------------------------------------------------------------
// MARK: - NSViewController extension

@implementation NSViewController (Cpp)

// MARK: Instance methods

//----------------------------------------------------------------------------------------------------------------------
- (void) performWithResultProgressViewController:(AKTProgressViewController*) progressViewController
		progress:(const I<CProgress>&) progress
		shouldPresentProc:
				(BOOL (^)(UniversalTimeInterval elapsedTimeInterval, const OV<Float32>& progressValue))
						shouldPresentProc
		proc:
				(void* _Nullable (^)(__unsafe_unretained NSViewController* viewController,
						const I<CProgress>& progress)) proc
		cancelProc:(void (^)(__unsafe_unretained NSViewController* viewController)) cancelProc
		completionProc:
				(void (^)(__unsafe_unretained NSViewController* viewController, void* result, BOOL wasCancelled))
						completionProc
{
	// Perform
	[self performWithResultProgressViewController:progressViewController progress:progress
			shouldPresentProc:shouldPresentProc
			procDispatchQueue:dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0) proc:proc
			cancelProc:cancelProc completionProc:completionProc];
}

//----------------------------------------------------------------------------------------------------------------------
- (void) performWithResultProgressViewController:(AKTProgressViewController*) progressViewController
		progress:(const I<CProgress>&) progress
		proc:
				(void* _Nullable (^)(__unsafe_unretained NSViewController* viewController,
						const I<CProgress>& progress)) proc
		cancelProc:(void (^)(__unsafe_unretained NSViewController* viewController)) cancelProc
		completionProc:
				(void (^)(__unsafe_unretained NSViewController* viewController, void* result, BOOL wasCancelled))
						completionProc;
{
	// Perform
	[self performWithResultProgressViewController:progressViewController progress:progress
			shouldPresentProc:^BOOL(UniversalTimeInterval, const OV<Float32>&){ return YES; }
			procDispatchQueue:dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0) proc:proc
			cancelProc:cancelProc completionProc:completionProc];
}

//----------------------------------------------------------------------------------------------------------------------
- (void) performWithProgressViewController:(AKTProgressViewController*) progressViewController
		progress:(const I<CProgress>&) progress
		proc:(void (^)(__unsafe_unretained NSViewController* viewController, const I<CProgress>& progress)) proc
		cancelProc:(void (^)(__unsafe_unretained NSViewController* viewController)) cancelProc
		completionProc:
				(void (^)(__unsafe_unretained NSViewController* viewController, BOOL wasCancelled)) completionProc
{
	// Perform
	[self performWithResultProgressViewController:progressViewController progress:progress
			shouldPresentProc:^BOOL(UniversalTimeInterval, const OV<Float32>&){ return YES; }
			procDispatchQueue:dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)
			proc:^void*(NSViewController* viewController, const I<CProgress>& progress_){
				// Call proc
				proc(viewController, progress_);

				return nil;
			}
			cancelProc:cancelProc
			completionProc:^(NSViewController* viewController, void* result, BOOL wasCancelled){
				// Call completion proc
				completionProc(viewController, wasCancelled);
			}];
}

//----------------------------------------------------------------------------------------------------------------------
- (void) performWithProgressViewController:(AKTProgressViewController*) progressViewController
		progress:(const I<CProgress>&) progress
		proc:(void (^)(__unsafe_unretained NSViewController* viewController, const I<CProgress>& progress)) proc
		cancelProc:(void (^)(__unsafe_unretained NSViewController* viewController)) cancelProc
{
	// Perform
	[self performWithResultProgressViewController:progressViewController progress:progress
			shouldPresentProc:^BOOL(UniversalTimeInterval, const OV<Float32>&){ return YES; }
			procDispatchQueue:dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)
			proc:^void*(NSViewController* viewController, const I<CProgress>& progress_){
				// Call proc
				proc(viewController, progress_);

				return nil;
			}
			cancelProc:cancelProc
			completionProc:^(NSViewController* viewController, void* result, BOOL wasCancelled){}];
}

//----------------------------------------------------------------------------------------------------------------------
- (void) registerNotificationObserverForNotificationCenterAndName:
				(const SNotificationCenterAndName&) notificationCenterAndName
		proc:(NSViewControllerNotificationProc) proc
{
	// Add notification observer
	[self.cppNotificationCenterObservers
			addObject:
					[[NSViewControllerNotificationObserver alloc]
							initWithNotificationCenter:notificationCenterAndName.getNotificationCenter()
							notificationName:notificationCenterAndName.getNotificationName()
							sender:OR<const CNotificationCenter::Sender>() notificationProc:proc]];
}

//----------------------------------------------------------------------------------------------------------------------
- (void) registerNotificationObserverForNotificationCenter:(CNotificationCenter&) notificationCenter
		notificationName:(const CString&) notificationName sender:(const CNotificationCenter::Sender&) sender
		proc:(NSViewControllerNotificationProc) proc
{
	// Add notification observer
	[self.cppNotificationCenterObservers
			addObject:
					[[NSViewControllerNotificationObserver alloc] initWithNotificationCenter:notificationCenter
							notificationName:notificationName sender:OR<const CNotificationCenter::Sender>(sender)
							notificationProc:proc]];
}

//----------------------------------------------------------------------------------------------------------------------
- (void) registerNotificationObserverForNotificationCenter:(CNotificationCenter&) notificationCenter
		notificationName:(const CString&) notificationName proc:(NSViewControllerNotificationProc) proc
{
	// Add notification observer
	[self.cppNotificationCenterObservers
			addObject:
					[[NSViewControllerNotificationObserver alloc] initWithNotificationCenter:notificationCenter
							notificationName:notificationName sender:OR<const CNotificationCenter::Sender>()
							notificationProc:proc]];
}

//----------------------------------------------------------------------------------------------------------------------
- (void) unregisterNotificationObservers
{
	// Remove notification observers.  Each unregisters as it is released.
	[self.cppNotificationCenterObservers removeAllObjects];
}


// MARK: Private methods

//----------------------------------------------------------------------------------------------------------------------
- (NSMutableArray<NSViewControllerNotificationObserver*>*) cppNotificationCenterObservers
//----------------------------------------------------------------------------------------------------------------------
{
	// Setup
	static	const	void*	sKey = &sKey;

	// Get or create notification observers
	NSMutableArray<NSViewControllerNotificationObserver*>*	cppNotificationCenterObservers =
																	objc_getAssociatedObject(self, sKey);
	if (cppNotificationCenterObservers == nil) {
		// Create
		cppNotificationCenterObservers = [NSMutableArray array];

		// Associate
		objc_setAssociatedObject(self, sKey, cppNotificationCenterObservers, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
	}

	return cppNotificationCenterObservers;
}

//----------------------------------------------------------------------------------------------------------------------
- (void) performWithResultProgressViewController:(AKTProgressViewController*) progressViewController
		progress:(const I<CProgress>&) progress
		shouldPresentProc:
				(BOOL (^)(UniversalTimeInterval elapsedTimeInterval, const OV<Float32>& progressValue))
						shouldPresentProc
		procDispatchQueue:(dispatch_queue_t) procDispatchQueue
		proc:
				(void* _Nullable (^)(__unsafe_unretained NSViewController* viewController,
							const I<CProgress>& progress)) proc
		cancelProc:(void (^)(__unsafe_unretained NSViewController* viewController)) cancelProc
		completionProc:
				(void (^)(__unsafe_unretained NSViewController* viewController, void* result, BOOL wasCancelled))
						completionProc
{
	// Setup
	__block				BOOL			isCancelled = NO;
	__unsafe_unretained	typeof(self)	unsafeUnretainedSelf = self;
	progressViewController.cancelProc = ^{
		// Cancelled
		isCancelled = YES;

		// Call cancel proc
		cancelProc(unsafeUnretainedSelf);
	};

	// Update UI for the progress as it starts
	progressViewController.progressUpdateInfo.notify(*progress);

	// Perform on proc dispatch queue
	__block	I<CProgress>			progressUse(progress);
			dispatch_semaphore_t	finishedSemaphore = dispatch_semaphore_create(0);
	dispatch_async(procDispatchQueue, ^{
		// Call proc
		void*	result = proc(unsafeUnretainedSelf, progressUse);
		dispatch_semaphore_signal(finishedSemaphore);

		// Jump to main queue
		dispatch_async(dispatch_get_main_queue(), ^{
			// Check if presented
			if (progressViewController.presentingViewController != nil)
				// Dismiss
				[unsafeUnretainedSelf dismissViewController:progressViewController];

			// Call completion proc
			completionProc(unsafeUnretainedSelf, result, isCancelled);
		});
	});

	// Wait for the proc to finish, checking periodically if should present
	UniversalTime	startTime = SUniversalTime::getCurrent();
	while (true) {
		// Check if should present
		if (shouldPresentProc(SUniversalTime::getCurrent() - startTime, progress->getValue())) {
			// Present as sheet
			[self presentViewControllerAsSheet:progressViewController];
			break;
		}

		// Wait
		if (dispatch_semaphore_wait(finishedSemaphore, dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 60)) == 0)
			// Finished
			break;
	}
}

@end

//----------------------------------------------------------------------------------------------------------------------
//----------------------------------------------------------------------------------------------------------------------
// MARK: - Local proc definitions

//----------------------------------------------------------------------------------------------------------------------
void sHandleNotification(const CString& notificationName, const OR<CNotificationCenter::Sender>& sender,
		const CDictionary& info, void* userData)
//----------------------------------------------------------------------------------------------------------------------
{
	// Call proc
	((__bridge NSViewControllerNotificationObserver*) userData).notificationProc(notificationName, sender, info);
}
