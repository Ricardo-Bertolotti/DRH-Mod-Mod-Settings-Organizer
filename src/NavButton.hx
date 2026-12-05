package mods.mod_settings_organizer;

import brain.uI.UIObject;
import facade.DBFacade;
import openfl.display.MovieClip;
import openfl.events.MouseEvent;

/**
 * One of our clips made a button the game's menu navigation knows: a controller reaches it with up and
 * down like the rows, and its select does what a click does.
 */
class NavButton extends UIObject {
	var picked:Void->Void;

	var focused:Void->Void;

	var glow:Bool->Void;

	public function new(facade:DBFacade, clip:MovieClip, picked:Void->Void, focused:Void->Void, glow:Bool->Void) {
		super(facade, clip);
		this.picked = picked;
		this.focused = focused;
		this.glow = glow;
		clip.addEventListener(MouseEvent.CLICK, clicked);
	}

	function clicked(_):Void {
		picked();
	}

	override public function onSelected(fromController:Bool = false) {
		picked();
	}

	override function onRollOver(event:MouseEvent) {
		super.onRollOver(event);
		glow(true);
		focused();
	}

	override function onRollOut(event:MouseEvent) {
		super.onRollOut(event);
		glow(false);
	}

	override public function destroy() {
		if (root != null)
			root.removeEventListener(MouseEvent.CLICK, clicked);
		super.destroy();
	}
}
