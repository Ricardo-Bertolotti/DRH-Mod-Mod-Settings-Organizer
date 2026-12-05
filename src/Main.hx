package mods.mod_settings_organizer;

import mods.api.Context;
import mods.api.Mod;
import openfl.display.DisplayObject;
import openfl.events.Event;
import openfl.events.EventDispatcher;

/**
 * Mod Settings Organizer: the MODS page of the settings with a sort line (A-Z or Z-A, favorites
 * always first), each mod under its name at the tabs' size with a favorite star, its options folded
 * until a click (or a controller's select) shows them.
 *
 * Nothing runs per frame. The settings pop-up lives on the pop-up layer: when rows are added to a scroll
 * list there, the page is organized once, on the next tick, after the game has linked its rows for the
 * controller. Everything it holds, the prefs read for the page included, is let go when the pop-up
 * closes; the prefs file is written only when something changes.
 */
class Main extends Mod {
	static inline final POPUP_LAYER = 105;

	var layer:Null<EventDispatcher>;

	var organizer:Null<Organizer>;

	override public function ready(ctx:Context):Void {
		var facade = ctx.core.facade;
		if (facade == null)
			return;
		organizer = new Organizer(facade, ctx.log, ctx.data + "/prefs.json");
		layer = facade.sceneGraphManager.getLayer(POPUP_LAYER);
		if (layer != null)
			layer.addEventListener(Event.ADDED, added);
	}

	override public function dispose():Void {
		if (layer != null)
			layer.removeEventListener(Event.ADDED, added);
		layer = null;
		if (organizer != null)
			organizer.clear();
		organizer = null;
	}

	/** Something added on the pop-up layer: only a row or header put in a scroll list matters. */
	function added(event:Event):Void {
		var target:DisplayObject = cast event.target;
		var list = target.parent;
		if (list == null || organizer == null || Organizer.isOurs(target) || list.scrollRect == null)
			return;
		organizer.listChanged(list);
	}
}
