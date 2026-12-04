//----------------------------------------------------------------------------------------------------------------------
//	NSView+Extensions.swift			©2021 Stevo Brock		All rights reserved.
//----------------------------------------------------------------------------------------------------------------------

import AppKit

//----------------------------------------------------------------------------------------------------------------------
// MARK: NSView extension
public extension NSView {

	// MARK: Types
	typealias ModifierFlagsChangedProc = (_ event :NSEvent) -> Void

	// MARK: Properties
	static	private	var	modifierFlagsChangedProcKey :Void?

	@objc	var	modifierFlagsChangedProc :ModifierFlagsChangedProc? {
					get { (objc_getAssociatedObject(self, &NSView.modifierFlagsChangedProcKey) as?
							NSViewModifierFlagsChangedProcObject)?.modifierFlagsChangedProc }
					set {
						// Store.  Replacing or removing the object removes its event monitor.
						objc_setAssociatedObject(self, &NSView.modifierFlagsChangedProcKey,
								(newValue != nil) ? NSViewModifierFlagsChangedProcObject(self, newValue!) : nil,
								.OBJC_ASSOCIATION_RETAIN_NONATOMIC)
					}
				}

	@objc	var aktBackgroundColor :NSColor? {
						get {
							// Retrieve color
							guard let color = layer?.backgroundColor else { return nil }

							return NSColor(cgColor: color)
						}
						set {
							// Update
							self.wantsLayer = true
							self.layer?.backgroundColor = newValue?.cgColor
						}
					}

	// MARK: NSViewModifierFlagsChangedProcObject
	@MainActor
	@objc class NSViewModifierFlagsChangedProcObject : NSObject {

		// MARK: Properties
		unowned				let	view :NSView
							let	modifierFlagsChangedProc :ModifierFlagsChangedProc

		nonisolated(unsafe)	var	eventMonitor :Any?

		// MARK: Lifecycle methods
		//--------------------------------------------------------------------------------------------------------------
		init(_ view :NSView, _ modifierFlagsChangedProc :@escaping ModifierFlagsChangedProc) {
			// Store
			self.view = view
			self.modifierFlagsChangedProc = modifierFlagsChangedProc

			// Do super
			super.init()

			// Install event monitor
			self.eventMonitor =
					NSEvent.addLocalMonitorForEvents(matching: .flagsChanged) { [unowned self] event in
						// Local event monitors are called on the main thread
						MainActor.assumeIsolated() {
							// Check if the pointer is over this view in the key window
							if let window = self.view.window, window.isKeyWindow,
									let hitView = window.contentView?.hitTest(window.mouseLocationOutsideOfEventStream),
									hitView.isDescendant(of: self.view) {
								// Call proc
								self.modifierFlagsChangedProc(event)
							}
						}

						return event
					}
		}

		//--------------------------------------------------------------------------------------------------------------
		deinit {
			// Remove event monitor
			if let eventMonitor = self.eventMonitor { NSEvent.removeMonitor(eventMonitor) }
		}
	}

	// MARK: Constraint methods
	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func alignLeading(to view :NSView, constant :CGFloat = 0.0, activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: constant)

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func alignLeading(to view :NSView, constant :CGFloat = 0.0, priority :NSLayoutConstraint.Priority,
			activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: constant)
		constraint.priority = priority

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func alignTrailing(to view :NSView, constant :CGFloat = 0.0, activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: constant)

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func alignTrailing(to view :NSView, constant :CGFloat = 0.0, priority :NSLayoutConstraint.Priority,
			activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: constant)
		constraint.priority = priority

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc(alignTrailingGreaterThanEqualTo:constant:activate:)
	func alignTrailing(greaterThanOrEqualTo view :NSView, constant :CGFloat = 0.0, activate :Bool = true) ->
			NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.trailingAnchor.constraint(greaterThanOrEqualTo: view.trailingAnchor, constant: constant)

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc(alignTrailingGreaterThanEqualTo:constant:priority:activate:)
	func alignTrailing(greaterThanOrEqualTo view :NSView, constant :CGFloat = 0.0,
			priority :NSLayoutConstraint.Priority, activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.trailingAnchor.constraint(greaterThanOrEqualTo: view.trailingAnchor, constant: constant)
		constraint.priority = priority

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc(alignTrailingLessThanEqualTo:constant:activate:)
	func alignTrailing(lessThanOrEqualTo view :NSView, constant :CGFloat = 0.0, activate :Bool = true) ->
			NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: constant)

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc(alignTrailingLessThanEqualTo:constant:priority:activate:)
	func alignTrailing(lessThanOrEqualTo view :NSView, constant :CGFloat = 0.0,
			priority :NSLayoutConstraint.Priority, activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: constant)
		constraint.priority = priority

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func alignTop(to view :NSView, constant :CGFloat = 0.0, activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.topAnchor.constraint(equalTo: view.topAnchor, constant: constant)

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func alignTop(to view :NSView, constant :CGFloat = 0.0, priority :NSLayoutConstraint.Priority,
			activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.topAnchor.constraint(equalTo: view.topAnchor, constant: constant)
		constraint.priority = priority

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func alignCenterX(to view :NSView, constant :CGFloat = 0.0, activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.centerXAnchor.constraint(equalTo: view.centerXAnchor, constant: constant)

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func alignCenterX(to view :NSView, constant :CGFloat = 0.0, priority :NSLayoutConstraint.Priority,
			activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.centerXAnchor.constraint(equalTo: view.centerXAnchor, constant: constant)
		constraint.priority = priority

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func alignCenterY(to view :NSView, constant :CGFloat = 0.0, activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: constant)

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func alignCenterY(to view :NSView, constant :CGFloat = 0.0, priority :NSLayoutConstraint.Priority,
			activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: constant)
		constraint.priority = priority

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func alignBottom(to view :NSView, constant :CGFloat = 0.0, activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: constant)

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func alignBottom(to view :NSView, constant :CGFloat = 0.0, priority :NSLayoutConstraint.Priority,
			activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: constant)
		constraint.priority = priority

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func center(in view :NSView, activate :Bool = true) -> [NSLayoutConstraint] {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraints =
					[
						self.centerXAnchor.constraint(equalTo: view.centerXAnchor),
						self.centerYAnchor.constraint(equalTo: view.centerYAnchor),
					]

		// Check if need to activate
		if activate { NSLayoutConstraint.activate(constraints) }

		return constraints
	}

	//------------------------------------------------------------------------------------------------------------------
	func constraints(between view1 :NSView, and view2 :NSView) -> [NSLayoutConstraint] {
		// Filter all constraints
		return self.constraints.filter(
				{ (($0.firstItem === view1) && ($0.secondItem === view2)) ||
						(($0.firstItem === view2) && ($0.secondItem === view1)) })
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	func fit(horizontallyWithin view :NSView, multiplier :CGFloat = 1.0, constant :CGFloat = 0.0,
			priority :NSLayoutConstraint.Priority? = nil, activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint =
					self.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor, multiplier: multiplier,
							constant: constant)
		if priority != nil { constraint.priority = priority! }

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc(limitWidthToMaximum:priority:activate:)
	func limit(widthToMaximum value :CGFloat, priority :NSLayoutConstraint.Priority, activate :Bool = true) ->
			NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint =
					NSLayoutConstraint(item: self, attribute: .width, relatedBy: .lessThanOrEqual, toItem: nil,
							attribute: .notAnAttribute, multiplier: 1.0, constant: value)
		constraint.priority = priority

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc(limitWidthToMaximum:activate:)
	func limit(widthToMaximum value :CGFloat, activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint =
					NSLayoutConstraint(item: self, attribute: .width, relatedBy: .lessThanOrEqual, toItem: nil,
							attribute: .notAnAttribute, multiplier: 1.0, constant: value)

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc(limitWidthToMinimum:priority:activate:)
	func limit(widthToMinimum value :CGFloat, priority :NSLayoutConstraint.Priority, activate :Bool = true) ->
			NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint =
					NSLayoutConstraint(item: self, attribute: .width, relatedBy: .greaterThanOrEqual, toItem: nil,
							attribute: .notAnAttribute, multiplier: 1.0, constant: value)
		constraint.priority = priority

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc(limitWidthToMinimum:activate:)
	func limit(widthToMinimum value :CGFloat, activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint =
					NSLayoutConstraint(item: self, attribute: .width, relatedBy: .greaterThanOrEqual, toItem: nil,
							attribute: .notAnAttribute, multiplier: 1.0, constant: value)

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc(limitHeightToMaximum:priority:activate:)
	func limit(heightToMaximum value :CGFloat, priority :NSLayoutConstraint.Priority, activate :Bool = true) ->
			NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint =
					NSLayoutConstraint(item: self, attribute: .height, relatedBy: .lessThanOrEqual, toItem: nil,
							attribute: .notAnAttribute, multiplier: 1.0, constant: value)
		constraint.priority = priority

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc(limitHeightToMaximum:activate:)
	func limit(heightToMaximum value :CGFloat, activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint =
					NSLayoutConstraint(item: self, attribute: .height, relatedBy: .lessThanOrEqual, toItem: nil,
							attribute: .notAnAttribute, multiplier: 1.0, constant: value)

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc(limitHeightToMinimum:priority:activate:)
	func limit(heightToMinimum value :CGFloat, priority :NSLayoutConstraint.Priority, activate :Bool = true) ->
			NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint =
					NSLayoutConstraint(item: self, attribute: .height, relatedBy: .greaterThanOrEqual, toItem: nil,
							attribute: .notAnAttribute, multiplier: 1.0, constant: value)
		constraint.priority = priority

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc(limitHeightToMinimum:activate:)
	func limit(heightToMinimum value :CGFloat, activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint =
					NSLayoutConstraint(item: self, attribute: .height, relatedBy: .greaterThanOrEqual, toItem: nil,
							attribute: .notAnAttribute, multiplier: 1.0, constant: value)

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func match(_ view :NSView, activate :Bool = true) -> [NSLayoutConstraint] {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraints =
					[
						self.centerXAnchor.constraint(equalTo: view.centerXAnchor),
						self.centerYAnchor.constraint(equalTo: view.centerYAnchor),
						self.widthAnchor.constraint(equalTo: view.widthAnchor),
						self.heightAnchor.constraint(equalTo: view.heightAnchor),
					]

		// Check if need to activate
		if activate { NSLayoutConstraint.activate(constraints) }

		return constraints
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func match(widthOf view :NSView, activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.widthAnchor.constraint(equalTo: view.widthAnchor)

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func match(heightOf view :NSView, activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.heightAnchor.constraint(equalTo: view.heightAnchor)

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func match(sizeOf view :NSView, activate :Bool = true) -> [NSLayoutConstraint] {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraints =
					[
						self.widthAnchor.constraint(equalTo: view.widthAnchor),
						self.heightAnchor.constraint(equalTo: view.heightAnchor),
					]

		// Check if need to activate
		if activate { NSLayoutConstraint.activate(constraints) }

		return constraints
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func setWidth(to constant :CGFloat) -> NSLayoutConstraint {
		// Set width
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint =
					NSLayoutConstraint(item: self, attribute: .width, relatedBy: .equal, toItem: nil,
							attribute: .notAnAttribute, multiplier: 1.0, constant: constant)
		NSLayoutConstraint.activate([constraint])

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func setWidth(to constant :CGFloat, priority :NSLayoutConstraint.Priority) -> NSLayoutConstraint {
		// Set width
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint =
					NSLayoutConstraint(item: self, attribute: .width, relatedBy: .equal, toItem: nil,
							attribute: .notAnAttribute, multiplier: 1.0, constant: constant)
		constraint.priority = priority
		NSLayoutConstraint.activate([constraint])

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func setHeight(to constant :CGFloat) -> NSLayoutConstraint {
		// Set width
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint =
					NSLayoutConstraint(item: self, attribute: .height, relatedBy: .equal, toItem: nil,
							attribute: .notAnAttribute, multiplier: 1.0, constant: constant)
		NSLayoutConstraint.activate([constraint])

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func setHeight(to constant :CGFloat, priority :NSLayoutConstraint.Priority) -> NSLayoutConstraint {
		// Set width
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint =
					NSLayoutConstraint(item: self, attribute: .height, relatedBy: .equal, toItem: nil,
							attribute: .notAnAttribute, multiplier: 1.0, constant: constant)
		constraint.priority = priority
		NSLayoutConstraint.activate([constraint])

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func spaceHorizontally(from view :NSView, constant :CGFloat = 0.0, activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.leadingAnchor.constraint(equalTo: view.trailingAnchor, constant: constant)

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func spaceHorizontally(from view :NSView, constant :CGFloat = 0.0, priority :NSLayoutConstraint.Priority,
			activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.leadingAnchor.constraint(equalTo: view.trailingAnchor, constant: constant)
		constraint.priority = priority

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func spaceVertically(from view :NSView, constant :CGFloat = 0.0, activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.topAnchor.constraint(equalTo: view.bottomAnchor, constant: constant)

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	//------------------------------------------------------------------------------------------------------------------
	@discardableResult
	@objc
	func spaceVertically(from view :NSView, constant :CGFloat = 0.0, priority :NSLayoutConstraint.Priority,
			activate :Bool = true) -> NSLayoutConstraint {
		// Setup
		self.translatesAutoresizingMaskIntoConstraints = false

		let	constraint = self.topAnchor.constraint(equalTo: view.bottomAnchor, constant: constant)
		constraint.priority = priority

		// Check if need to activate
		if activate { NSLayoutConstraint.activate([constraint]) }

		return constraint
	}

	// MARK: Instance methods
	//------------------------------------------------------------------------------------------------------------------
	@objc(setEnabled:animated:)
	func set(isEnabled :Bool, animated :Bool = false) {
		// Iterate subviews
		self.subviews.forEach() {
			// Check if is NSControl
			if let control = $0 as? NSControl {
				// Update enabled
				if animated {
					// Animated
					control.animator().isEnabled = isEnabled
				} else {
					// Not animated
					control.isEnabled = isEnabled
				}
			} else {
				// Assume NSView
				$0.set(isEnabled: isEnabled, animated: animated)
			}
		}
	}

	//------------------------------------------------------------------------------------------------------------------
	@objc(setHidden:animated:)
	func set(isHidden :Bool, animated :Bool = false) {
		// Check animated
		if animated {
			// Animated
			self.animator().isHidden = isHidden
		} else {
			// Not animated
			self.isHidden = isHidden
		}
	}
}
