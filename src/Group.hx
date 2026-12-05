package mods.mod_settings_organizer;

import dBGlobals.DBGlobal;
import openfl.display.DisplayObject;
import openfl.display.Graphics;
import openfl.display.MovieClip;
import openfl.display.Shape;
import openfl.text.TextField;
import settings.view.rows.SettingRow;

/**
 * One mod's part of the page: the header the game drew for it (hidden while ours shows), its rows, and
 * ours in its place: the favorite star, the name at the tabs' size, a line, and the fold arrow.
 */
class Group {
	public static inline final COLOR = 0xFFC400;

	static inline final OUTLINE = 0x3A1E00;

	public static inline final ARROW_WIDTH = 22.0;

	public static inline final ARROW_HEIGHT = 14.0;

	/** The header's text as the game shows it, the key it sorts and is remembered by. */
	public var name(default, null):String;

	/** Null for rows the game put under no header: they stay on top, always shown. */
	public var header(default, null):Null<DisplayObject>;

	public var rows(default, null):Array<SettingRow> = [];

	public var open:Bool = false;

	public var favorite:Bool = false;

	/** Our header (name, line, arrow), its favorite star, and how much room they take. */
	public var clip(default, null):Null<MovieClip>;

	public var star(default, null):Null<MovieClip>;

	public var height(default, null):Float = 0;

	public var button:Null<NavButton>;

	public var starButton:Null<NavButton>;

	var arrow:Null<Shape>;

	var starShape:Null<Shape>;

	var starSize:Float = 0;

	public function new(name:String, header:Null<DisplayObject>) {
		this.name = name;
		this.header = header;
	}

	/** Our header over the list's `width`, its text in `style` (on two lines when long), its star at `left`. */
	public function make(width:Float, left:Float, style:Style, name:String):Void {
		// The star's size from one line of the name.
		var one:TextField = style.text("M", 0, 100);
		starSize = Math.min(one.height - 6, 30);
		var nameX = left + starSize + 14;
		var title:TextField = style.text(this.name, nameX, width - nameX - left - ARROW_WIDTH - 16, true);
		var line = title.height + 1;
		height = line + 2 + Style.GAP * 2;

		star = new MovieClip();
		star.name = name;
		hitArea(star, nameX - 4, height);
		starShape = new Shape();
		starShape.x = left + starSize / 2;
		starShape.y = line / 2;
		star.addChild(starShape);
		star.buttonMode = true;
		star.useHandCursor = true;

		var made = new MovieClip();
		made.name = name;
		made.addChild(title);
		made.graphics.beginFill(0x000000, 0.01);
		made.graphics.drawRect(nameX - 4, 0, width - nameX + 4, height);
		made.graphics.endFill();
		made.graphics.beginFill(COLOR, 0.7);
		made.graphics.drawRect(left, line, width - left * 2, 2);
		made.graphics.endFill();
		made.buttonMode = true;
		made.useHandCursor = true;
		arrow = new Shape();
		arrow.x = width - left - ARROW_WIDTH - 4;
		arrow.y = (line - ARROW_HEIGHT) / 2;
		made.addChild(arrow);
		clip = made;
		draw();
		if (header != null)
			header.visible = false;
	}

	static function hitArea(target:MovieClip, width:Float, height:Float):Void {
		// Nearly clear but not 0: a fill must be drawn for the area to take the mouse.
		target.graphics.beginFill(0x000000, 0.01);
		target.graphics.drawRect(0, 0, width, height);
		target.graphics.endFill();
	}

	/** Places both at `y`. */
	public function place(y:Float):Void {
		if (clip != null)
			clip.y = y;
		if (star != null)
			star.y = y;
	}

	/** The arrow down when folded (click to show), up when open; the star filled when a favorite. */
	public function draw():Void {
		if (arrow != null)
			drawArrow(arrow.graphics, open);
		if (starShape != null) {
			var g = starShape.graphics;
			g.clear();
			if (favorite) {
				g.lineStyle(2, OUTLINE);
				g.beginFill(COLOR);
			} else
				g.lineStyle(2, COLOR, 0.8);
			drawStar(g, starSize / 2);
			if (favorite)
				g.endFill();
		}
	}

	/** The arrow, pointing up or down, from 0, 0. */
	public static function drawArrow(g:Graphics, up:Bool):Void {
		g.clear();
		g.beginFill(COLOR);
		if (up) {
			g.moveTo(0, ARROW_HEIGHT);
			g.lineTo(ARROW_WIDTH, ARROW_HEIGHT);
			g.lineTo(ARROW_WIDTH / 2, 0);
		} else {
			g.moveTo(0, 0);
			g.lineTo(ARROW_WIDTH, 0);
			g.lineTo(ARROW_WIDTH / 2, ARROW_HEIGHT);
		}
		g.endFill();
	}

	/** A five-pointed star of radius `r` around 0, 0, point up. */
	public static function drawStar(g:Graphics, r:Float):Void {
		for (i in 0...11) {
			var radius = i % 2 == 0 ? r : r * 0.45;
			var angle = -Math.PI / 2 + i * Math.PI / 5;
			var x = Math.cos(angle) * radius;
			var y = Math.sin(angle) * radius;
			if (i == 0)
				g.moveTo(x, y);
			else
				g.lineTo(x, y);
		}
	}

	/** The game's glow, as on its rows, while the mouse or a controller is on the name or the star. */
	public function highlight(on:Bool):Void {
		if (clip != null)
			clip.filters = on ? [DBGlobal.UI_ROLLOVER_FILTER] : [];
	}

	public function highlightStar(on:Bool):Void {
		if (star != null)
			star.filters = on ? [DBGlobal.UI_ROLLOVER_FILTER] : [];
	}

	/** Takes ours away and gives the game's header back; the rows are left as they are. */
	public function destroy():Void {
		for (b in [button, starButton])
			if (b != null)
				b.destroy();
		button = null;
		starButton = null;
		for (c in [clip, star])
			if (c != null && c.parent != null)
				c.parent.removeChild(c);
		if (header != null)
			header.visible = true;
		clip = null;
		star = null;
		arrow = null;
		starShape = null;
		rows = [];
		header = null;
	}
}
