package mods.mod_settings_organizer;

import brain.uI.UIObject;
import dBGlobals.DBGlobal;
import facade.DBFacade;
import openfl.display.MovieClip;
import openfl.display.Shape;
import openfl.text.TextField;

/**
 * The sort choice, as the page's first line and lettered like a mod's name: SORT A-Z with an arrow down,
 * centered; a click turns it into Z-A with the arrow up, and back. It starts a little lower than a mod's
 * line, clear of the pop-up's title art.
 */
class Bar {
	/** Room above the words. */
	static inline final TOP = 10.0;

	/** Between the words and the arrow. */
	static inline final SPACE = 12.0;

	public var clip(default, null):MovieClip;

	public var height(default, null):Float = 0;

	public var button(default, null):NavButton;

	var prefs:Prefs;

	var changed:Void->Void;

	var text:TextField;

	var arrow:Shape = new Shape();

	var width:Float;

	public function new(facade:DBFacade, style:Style, width:Float, left:Float, prefs:Prefs, changed:Void->Void, name:String) {
		this.prefs = prefs;
		this.changed = changed;
		this.width = width;
		// Made with its words: a text field sizes itself to what it holds when made.
		text = style.text(words(), 0, width - left * 2);
		text.y = TOP;
		arrow.y = TOP + (text.height - Group.ARROW_HEIGHT) / 2;
		show();
		var line = TOP + text.height + 1;
		height = line + 2 + Style.GAP * 2;

		clip = new MovieClip();
		clip.name = name;
		clip.addChild(text);
		clip.addChild(arrow);
		clip.graphics.beginFill(0x000000, 0.01);
		clip.graphics.drawRect(left, 0, width - left * 2, height);
		clip.graphics.endFill();
		clip.graphics.beginFill(Group.COLOR, 0.9);
		clip.graphics.drawRect(left, line, width - left * 2, 2);
		clip.graphics.endFill();
		clip.buttonMode = true;

		var c = clip;
		button = new NavButton(facade, clip, pick, () -> {}, on -> c.filters = on ? [DBGlobal.UI_ROLLOVER_FILTER] : []);
	}

	function words():String {
		return prefs.nameDescending ? "SORT Z-A" : "SORT A-Z";
	}

	/** The words and the arrow, centered together. */
	function show():Void {
		text.text = words();
		text.width = text.textWidth + 6;
		text.x = (width - text.width - SPACE - Group.ARROW_WIDTH) / 2;
		arrow.x = text.x + text.width + SPACE;
		Group.drawArrow(arrow.graphics, prefs.nameDescending);
	}

	function pick():Void {
		prefs.nameDescending = !prefs.nameDescending;
		prefs.save();
		show();
		changed();
	}

	/** Up to `above`, down to `below`. */
	public function link(above:Null<UIObject>, below:Null<UIObject>):Void {
		button.clearNavigationAndInteractions();
		if (above != null)
			button.upNavigation = above;
		if (below != null)
			button.downNavigation = below;
	}

	public function destroy():Void {
		button.destroy();
		if (clip.parent != null)
			clip.parent.removeChild(clip);
	}
}
