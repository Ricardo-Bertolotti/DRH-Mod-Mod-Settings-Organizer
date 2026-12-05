package mods.mod_settings_organizer;

import openfl.text.TextField;
import openfl.text.TextFormat;
import openfl.text.TextFormatAlign;

/**
 * The lettering of the game's mod headers (its font, outline and yellow) at the size of the settings'
 * tab names (GRAPHICS, AUDIO...), so a mod's name reads like a tab's.
 */
class Style {
	public static inline final GAP = 4.0;

	/** When the tabs' size cannot be read: against the game's header size. */
	static inline final GROW = 1.6;

	var format:TextFormat;

	var embed:Bool;

	var filters:Array<openfl.filters.BitmapFilter>;

	/** `size`: the text size wanted, or 0 for the game's header size made bigger. */
	public function new(from:TextField, size:Float) {
		format = from.length > 0 ? from.getTextFormat(0, 1) : from.defaultTextFormat;
		var base:Float = format.size == null ? 18 : format.size;
		format.size = Std.int(size > 0 ? size : base * GROW);
		format.align = TextFormatAlign.LEFT;
		embed = from.embedFonts;
		filters = from.filters;
	}

	/** Text in this lettering at `x`, `width` wide; `wrap` to go on a second line. */
	public function text(value:String, x:Float, width:Float, wrap:Bool = false):TextField {
		var made = new TextField();
		made.embedFonts = embed;
		made.defaultTextFormat = format;
		made.filters = filters;
		made.selectable = false;
		made.mouseEnabled = false;
		made.multiline = wrap;
		made.wordWrap = wrap;
		made.x = x;
		made.width = Math.max(40, width);
		made.text = value;
		made.height = made.textHeight + 6;
		return made;
	}

	/** The text size that shows `text` as big, once inside `where` (both scaled by what holds them). */
	public static function sizeLike(text:TextField, where:openfl.display.DisplayObject):Float {
		var format = text.length > 0 ? text.getTextFormat(0, 1) : text.defaultTextFormat;
		if (format.size == null)
			return 0;
		var theirs = text.transform.concatenatedMatrix.d;
		var ours = where.transform.concatenatedMatrix.d;
		return ours > 0 && theirs > 0 ? format.size * theirs / ours : 0;
	}
}
