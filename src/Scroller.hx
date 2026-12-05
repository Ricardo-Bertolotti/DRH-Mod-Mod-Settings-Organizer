package mods.mod_settings_organizer;

import openfl.display.DisplayObject;
import openfl.display.DisplayObjectContainer;
import openfl.events.MouseEvent;
import openfl.geom.Rectangle;

/**
 * The MODS page's scrolling, fitted to what is shown. The game's scroll bar keeps the length of every
 * option, folded or not, and its range is the game's own; so while the page is ours, its art (the arrows,
 * the track and the yellow handle) is driven here instead: the wheel, the arrows, dragging the handle and
 * clicking the track move the list within what is shown, and the handle follows. Mouse events are taken
 * before the game's widgets see them (capture), only on that art and only while the page is ours.
 */
class Scroller {
	/** As far as the game's wheel and arrows move it. */
	static inline final STEP = 50.0;

	var list:DisplayObjectContainer;

	var art:DisplayObjectContainer;

	var slider:DisplayObjectContainer;

	var back:DisplayObject;

	var handle:DisplayObject;

	var up:Null<DisplayObject>;

	var down:Null<DisplayObject>;

	var range:Float = 0;

	var at:Float = 0;

	/** Where on the handle it was taken, while it is dragged. */
	var grip:Float = 0;

	/** The stage listened to while the handle is dragged, so the listeners go even if the pop-up has left. */
	var dragStage:Null<openfl.display.Stage>;

	/** Why the last `of` found none, for the log. */
	public static var missing(default, null):String = "";

	/**
	 * The settings' scroll bar by `list`: in the pop-up's art, a level or two up, named as the game's code
	 * names it (`slider` with its `back` and `handle`, `uparrow`, `downarrow`). Null when it is not so.
	 */
	public static function of(list:DisplayObjectContainer):Null<Scroller> {
		var art = list.parent;
		var slider:Null<DisplayObjectContainer> = null;
		for (_ in 0...3) {
			if (art == null)
				break;
			slider = Std.downcast(art.getChildByName("slider"), DisplayObjectContainer);
			if (slider != null)
				break;
			art = art.parent;
		}
		if (art == null || slider == null) {
			missing = "no slider by the list";
			return null;
		}
		var back = slider.getChildByName("back");
		var handle = slider.getChildByName("handle");
		if (back == null || handle == null || back.height <= 0) {
			missing = "slider without back or handle";
			return null;
		}
		missing = "";
		return new Scroller(list, art, slider, back, handle, art.getChildByName("uparrow"), art.getChildByName("downarrow"));
	}

	function new(list:DisplayObjectContainer, art:DisplayObjectContainer, slider:DisplayObjectContainer, back:DisplayObject, handle:DisplayObject,
			up:Null<DisplayObject>, down:Null<DisplayObject>) {
		this.list = list;
		this.art = art;
		this.slider = slider;
		this.back = back;
		this.handle = handle;
		this.up = up;
		this.down = down;
		art.addEventListener(MouseEvent.MOUSE_WHEEL, wheel, true);
		art.addEventListener(MouseEvent.MOUSE_DOWN, press, true);
	}

	/** The shown content's height: the range follows, the bar shows only when there is somewhere to go. */
	public function fit(content:Float):Void {
		var view = list.scrollRect;
		if (view == null)
			return;
		range = Math.max(0, content - view.height);
		for (part in [slider, up, down])
			if (part != null)
				part.visible = range > 0;
		moveTo(at);
	}

	/** Brings the band from `top` to `bottom` into view, moving as little as it can, as the game does. */
	public function reveal(top:Float, bottom:Float):Void {
		var view = list.scrollRect;
		if (view == null)
			return;
		if (top < at)
			moveTo(top);
		else if (bottom > at + view.height)
			moveTo(bottom - view.height);
	}

	function moveTo(y:Float):Void {
		var view = list.scrollRect;
		if (view == null)
			return;
		at = Math.max(0, Math.min(range, y));
		if (view.y != at)
			list.scrollRect = new Rectangle(view.x, at, view.width, view.height);
		// As the game places it: from the track's top at the start to its height at the end.
		handle.y = range > 0 ? at / range * back.height : 0;
	}

	function wheel(event:MouseEvent):Void {
		event.stopImmediatePropagation();
		moveTo(at - event.delta * STEP);
	}

	/**
	 * A press in the pop-up, seen before any of its widgets: on an arrow it steps, on the handle it drags,
	 * on the track the handle jumps there. Anywhere else it goes on to the game.
	 */
	function press(event:MouseEvent):Void {
		var target:DisplayObject = cast event.target;
		if (up != null && (target == up || isIn(target, up))) {
			event.stopImmediatePropagation();
			moveTo(at - STEP);
		} else if (down != null && (target == down || isIn(target, down))) {
			event.stopImmediatePropagation();
			moveTo(at + STEP);
		} else if (target == slider || isIn(target, slider)) {
			event.stopImmediatePropagation();
			if (range <= 0 || slider.stage == null)
				return;
			grip = handle.hitTestPoint(event.stageX, event.stageY, true) ? slider.mouseY - handle.y : 0;
			follow();
			dragStage = slider.stage;
			dragStage.addEventListener(MouseEvent.MOUSE_MOVE, drag);
			dragStage.addEventListener(MouseEvent.MOUSE_UP, release);
		}
	}

	static function isIn(target:DisplayObject, part:DisplayObject):Bool {
		var box = Std.downcast(part, DisplayObjectContainer);
		return box != null && box.contains(target);
	}

	function drag(_):Void {
		follow();
	}

	function follow():Void {
		var y = slider.mouseY - grip;
		moveTo(Math.max(0, Math.min(back.height, y)) / back.height * range);
	}

	function release(_):Void {
		stopDrag();
	}

	function stopDrag():Void {
		if (dragStage == null)
			return;
		dragStage.removeEventListener(MouseEvent.MOUSE_MOVE, drag);
		dragStage.removeEventListener(MouseEvent.MOUSE_UP, release);
		dragStage = null;
	}

	/** Gives the art back to the game's widgets; the game sets the bar again when it shows the next page. */
	public function destroy():Void {
		stopDrag();
		art.removeEventListener(MouseEvent.MOUSE_WHEEL, wheel, true);
		art.removeEventListener(MouseEvent.MOUSE_DOWN, press, true);
	}
}
