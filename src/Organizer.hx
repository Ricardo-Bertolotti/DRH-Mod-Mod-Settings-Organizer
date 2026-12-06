package mods.mod_settings_organizer;

import brain.uI.UIObject;
import facade.DBFacade;
import openfl.display.DisplayObject;
import openfl.display.DisplayObjectContainer;
import openfl.events.Event;
import openfl.text.TextField;
import settings.view.rows.SettingRow;

/**
 * Lays out the settings' MODS page: the sort line on top, then each mod under a header of ours (its
 * favorite star, its name at the tabs' size, the fold arrow), folded until clicked; the controller's
 * up, down, left and right linked through what is shown; the scrolling fitted to it (`Scroller`).
 *
 * The rows are the game's `SettingRow`s, reached through the menu navigation the game set up for them
 * (all public): from the focused tab or row, up to the first row, then down. Only their place, their
 * visibility, their up and down links and what their focus scrolls change.
 */
class Organizer {
	static inline final OURS = "mod_settings_organizer";

	static inline final CATEGORY = "mods";

	static inline final GAP = Style.GAP;

	var facade:DBFacade;

	var log:String->Void;

	var prefsFile:String;

	/** Read when the page is shown, let go when the settings close. */
	var prefs:Null<Prefs>;

	/** The settings' scroll list we organized, and one that changed and waits for the next tick. */
	var list:Null<DisplayObjectContainer>;

	var changed:Null<DisplayObjectContainer>;

	var groups:Array<Group> = [];

	/** Mods opened while this pop-up is up, kept across its tabs; forgotten when it closes. */
	var opened:Map<String, Bool> = new Map();

	/**
	 * Above the first row (the selected tab) and below the last (reset), as DRH 19 links them; null where the
	 * list loops (DRH 20). The rail is what steps right into the list.
	 */
	var above:Null<UIObject>;

	var below:Null<UIObject>;

	var rail:Array<UIObject> = [];

	var bar:Null<Bar>;

	var scroller:Null<Scroller>;

	public function new(facade:DBFacade, log:String->Void, prefsFile:String) {
		this.facade = facade;
		this.log = log;
		this.prefsFile = prefsFile;
	}

	public static function isOurs(target:DisplayObject):Bool {
		return target.name == OURS;
	}

	/** Rows or headers were added to a scroll list on the pop-up layer: look at it once, on the next tick. */
	public function listChanged(target:DisplayObjectContainer):Void {
		if (changed == null)
			haxe.Timer.delay(organize, 0);
		changed = target;
	}

	function organize():Void {
		var target = changed;
		changed = null;
		if (target == null || target.stage == null)
			return;
		var rows = findRows();
		if (rows.length == 0 || rows[0].root == null || rows[0].root.parent != target)
			return;
		// Rows already laid out (found from a shown one): something else was added.
		for (group in groups)
			if (group.rows.indexOf(rows[0]) >= 0)
				return;
		dropGroups();
		if (target != list) {
			forget();
			list = target;
			target.addEventListener(Event.REMOVED_FROM_STAGE, closed);
		}
		if (rows[0].definition == null || rows[0].definition.category != CATEGORY)
			return;
		var found = groupsOf(target, rows);
		var named = [for (group in found) if (group.header != null) group];
		if (named.length == 0)
			return;
		var title = firstText(named[0].header, 0);
		if (title == null)
			return;
		if (prefs == null)
			prefs = new Prefs(prefsFile, log);
		var last = rows[rows.length - 1];
		above = rowOf(rows[0].upNavigation) == null ? rows[0].upNavigation : null;
		below = rowOf(last.downNavigation) == null ? last.downNavigation : null;
		// The selected tab: above the first row, or left of every row when the list loops.
		var selected = above != null ? above : rows[0].leftNavigation;
		rail = railOf(rows[0], selected);
		groups = found;
		scroller = Scroller.of(target);
		// A row the controller reaches scrolls into view by what is shown, not by the game's full length.
		if (scroller != null)
			for (row in rows)
				row.focusedCallback = reveal;

		var tab = rail.length > 0 ? firstText(selected.root, 0) : null;
		var style = new Style(title, tab == null ? 0 : Style.sizeLike(tab, target));
		var width = target.scrollRect.width;
		var left = title.x;
		bar = new Bar(facade, style, width, left, prefs, sort, OURS);
		target.addChild(bar.clip);
		for (group in named) {
			group.favorite = prefs.isFavorite(group.name);
			group.make(width, left, style, OURS);
			target.addChild(group.star);
			target.addChild(group.clip);
			var g = group;
			group.button = new NavButton(facade, group.clip, () -> toggle(g), () -> show(g.clip.y, g.clip.y + g.height), g.highlight);
			group.starButton = new NavButton(facade, group.star, () -> favorite(g), () -> show(g.star.y, g.star.y + g.height), g.highlightStar);
		}
		sortGroups();
		layout();
		log("organized " + named.length + " mods, " + rows.length + " options" + (scroller == null ? "; the game's scrolling kept: " + Scroller.missing : ""));
	}

	/** The rows of the list just shown, through the navigation the game linked them with. */
	function findRows():Array<SettingRow> {
		var focused = facade.menuNavigationController.focusedUiObject;
		if (focused == null)
			return [];
		var row = rowOf(focused);
		if (row == null)
			row = rowOf(focused.rightNavigation);
		if (row == null && focused.downNavigation != null)
			row = rowOf(focused.downNavigation.rightNavigation);
		if (row == null)
			return [];
		// Up to the first row, or once round when the last row steps down to the first (DRH 20).
		var seen:Array<SettingRow> = [row];
		while (rowOf(row.upNavigation) != null && seen.indexOf(rowOf(row.upNavigation)) < 0) {
			row = rowOf(row.upNavigation);
			seen.push(row);
		}
		var rows:Array<SettingRow> = [];
		while (row != null && rows.indexOf(row) < 0) {
			rows.push(row);
			row = rowOf(row.downNavigation);
		}
		// A loop is walked from anywhere in it: top to bottom by their place.
		rows.sort((a, b) -> yOf(a) < yOf(b) ? -1 : (yOf(a) > yOf(b) ? 1 : 0));
		return rows;
	}

	static function yOf(row:SettingRow):Float {
		return row.root == null ? 0 : row.root.y;
	}

	static function rowOf(target:Null<UIObject>):Null<SettingRow> {
		return target == null ? null : Std.downcast(target, SettingRow);
	}

	/** The tabs and the reset button, from `from` (one of them): each steps right into the list's first row. */
	static function railOf(first:SettingRow, from:Null<UIObject>):Array<UIObject> {
		var top = from;
		if (top == null || top.rightNavigation != first)
			return [];
		var seen:Array<UIObject> = [top];
		while (top.upNavigation != null && top.upNavigation.rightNavigation == first && seen.indexOf(top.upNavigation) < 0) {
			top = top.upNavigation;
			seen.push(top);
		}
		var found:Array<UIObject> = [];
		var at = top;
		while (at != null && at.rightNavigation == first && found.indexOf(at) < 0) {
			found.push(at);
			at = at.downNavigation;
		}
		return found;
	}

	/** The game's headers in the list, each with the rows under it; rows under none come first. */
	function groupsOf(target:DisplayObjectContainer, rows:Array<SettingRow>):Array<Group> {
		var roots:Array<DisplayObject> = [for (row in rows) row.root];
		var headers:Array<Group> = [];
		for (i in 0...target.numChildren) {
			var child = target.getChildAt(i);
			if (roots.indexOf(child) >= 0 || isOurs(child))
				continue;
			var title = firstText(child, 0);
			if (title != null)
				headers.push(new Group(title.text, child));
		}
		if (headers.length == 0)
			return [];
		headers.sort((a, b) -> a.header.y < b.header.y ? -1 : (a.header.y > b.header.y ? 1 : 0));
		var loose = new Group("", null);
		loose.open = true;
		for (row in rows) {
			var owner = loose;
			for (group in headers)
				if (group.header.y <= row.root.y)
					owner = group;
			owner.rows.push(row);
		}
		for (group in headers)
			group.open = opened.get(group.name) == true;
		if (loose.rows.length > 0)
			headers.unshift(loose);
		return headers;
	}

	/** In the chosen order; rows under no header stay first. */
	function sortGroups():Void {
		if (prefs == null)
			return;
		var loose = groups.length > 0 && groups[0].header == null ? groups.shift() : null;
		var p = prefs;
		groups.sort((a, b) -> p.compare(a.name, b.name));
		if (loose != null)
			groups.unshift(loose);
	}

	/** A header's text field: the first one in it, a few levels down. */
	static function firstText(target:Null<DisplayObject>, depth:Int):Null<TextField> {
		if (target == null)
			return null;
		var text = Std.downcast(target, TextField);
		if (text != null)
			return text.text != null && text.text != "" ? text : null;
		var box = Std.downcast(target, DisplayObjectContainer);
		if (box == null || depth > 3)
			return null;
		for (i in 0...box.numChildren) {
			var found = firstText(box.getChildAt(i), depth + 1);
			if (found != null)
				return found;
		}
		return null;
	}

	/** Places the sort line, every header and shown row from the top, hides folded rows, links, fits. */
	function layout():Void {
		var y = 0.0;
		if (bar != null) {
			bar.clip.y = y;
			y += bar.height;
		}
		var shown:Array<UIObject> = [];
		for (group in groups) {
			var top = y;
			if (group.button != null) {
				group.place(y);
				group.draw();
				shown.push(group.button);
				y += group.height;
			}
			for (row in group.rows) {
				var show = group.open || group.button == null;
				row.visible = show;
				if (show) {
					row.root.y = y;
					y += row.height + GAP;
					shown.push(row);
				} else
					row.root.y = top;
			}
		}
		link(shown);
		if (scroller != null)
			scroller.fit(y);
	}

	/**
	 * Up and down through the sort line and what is shown, a star left of its name; the tabs and reset
	 * step right into the sort line, the last shown steps down to reset (DRH 19) or back to the top.
	 */
	function link(shown:Array<UIObject>):Void {
		if (shown.length == 0 || bar == null)
			return;
		for (item in shown) {
			item.clearUpNavigation();
			item.clearDownNavigation();
		}
		for (group in groups)
			if (group.starButton != null) {
				group.starButton.clearNavigationAndInteractions();
				group.button.clearLeftNavigation();
				group.starButton.isToTheLeftOf(group.button);
			}
		for (i in 0...shown.length - 1)
			shown[i].isAbove(shown[i + 1]);
		var first = bar.button;
		var last = shown[shown.length - 1];
		// Without the tab above and reset below (DRH 20), the list loops like the game's own.
		bar.link(above != null ? above : last, shown[0]);
		shown[0].upNavigation = first;
		last.downNavigation = below != null ? below : first;
		for (item in rail) {
			item.clearRightNavigation();
			item.rightNavigation = first;
		}
		// A row just folded away cannot keep the focus: its header takes it.
		var focused = rowOf(facade.menuNavigationController.focusedUiObject);
		if (focused != null && !focused.visible)
			for (group in groups)
				if (group.button != null && group.rows.indexOf(focused) >= 0)
					facade.menuNavigationController.setFocusedUiObject(group.button);
	}

	function toggle(group:Group):Void {
		group.open = !group.open;
		if (group.open)
			opened.set(group.name, true);
		else
			opened.remove(group.name);
		layout();
		if (group.open && group.rows.length > 0) {
			// Its options into view, then its header, as far as both fit.
			var last = group.rows[group.rows.length - 1];
			show(last.root.y, last.root.y + last.height);
			show(group.clip.y, group.clip.y + group.height);
		}
	}

	function favorite(group:Group):Void {
		if (prefs == null)
			return;
		prefs.turnFavorite(group.name);
		group.favorite = prefs.isFavorite(group.name);
		log((group.favorite ? "favorite: " : "not a favorite: ") + group.name);
		sort();
		show(group.clip.y, group.clip.y + group.height);
	}

	/** The order changed: everything moves to its new place. */
	function sort():Void {
		sortGroups();
		layout();
	}

	/** A row the controller (or the mouse) is on, into view. */
	function reveal(row:SettingRow):Void {
		if (row.root != null)
			show(row.root.y, row.root.y + row.height);
	}

	function show(top:Float, bottom:Float):Void {
		if (scroller != null)
			scroller.reveal(top, bottom);
	}

	/** Ours go and the game's headers come back; its rows are left, or gone with their page. */
	function dropGroups():Void {
		for (group in groups)
			group.destroy();
		groups = [];
		if (bar != null)
			bar.destroy();
		bar = null;
		if (scroller != null)
			scroller.destroy();
		scroller = null;
		above = null;
		below = null;
		rail = [];
	}

	/** The pop-up closed: everything it held is let go. */
	function closed(_):Void {
		clear();
	}

	function forget():Void {
		if (list != null)
			list.removeEventListener(Event.REMOVED_FROM_STAGE, closed);
		list = null;
		opened = new Map();
		prefs = null;
	}

	public function clear():Void {
		dropGroups();
		forget();
		changed = null;
	}
}
