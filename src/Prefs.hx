package mods.mod_settings_organizer;

/**
 * How the player sorts the page and which mods are favorites, in the mod's data folder (`prefs.json`).
 * Read when the settings show the MODS page, let go when they close, written only when something changes.
 */
class Prefs {
	/** By name: Z to A. */
	public var nameDescending:Bool = false;

	var favorites:Map<String, Bool> = new Map();

	var file:String;

	var log:String->Void;

	public function new(file:String, log:String->Void) {
		this.file = file;
		this.log = log;
		try {
			if (!sys.FileSystem.exists(file))
				return;
			var saved:Dynamic = haxe.Json.parse(sys.io.File.getContent(file));
			nameDescending = saved.nameDescending == true;
			var names:Array<Dynamic> = saved.favorites;
			if (names != null)
				for (name in names)
					favorites.set(Std.string(name), true);
		} catch (e:Dynamic) {
			log("prefs.json unreadable, starting from the defaults: " + e);
		}
	}

	public function isFavorite(name:String):Bool {
		return favorites.get(name) == true;
	}

	public function turnFavorite(name:String):Void {
		if (isFavorite(name))
			favorites.remove(name);
		else
			favorites.set(name, true);
		save();
	}

	/** The page's order: favorites first, then by name. */
	public function compare(a:String, b:String):Int {
		var fa = isFavorite(a);
		if (fa != isFavorite(b))
			return fa ? -1 : 1;
		var byName = compareNames(a, b);
		return nameDescending ? -byName : byName;
	}

	/** Letter by letter, case aside: string `<` is not trusted in every mod runtime. */
	static function compareNames(a:String, b:String):Int {
		a = a.toUpperCase();
		b = b.toUpperCase();
		var n = a.length < b.length ? a.length : b.length;
		for (i in 0...n) {
			var x = a.charCodeAt(i);
			var y = b.charCodeAt(i);
			if (x != y)
				return x < y ? -1 : 1;
		}
		return a.length - b.length;
	}

	public function save():Void {
		try {
			sys.io.File.saveContent(file, haxe.Json.stringify({
				nameDescending: nameDescending,
				favorites: [for (name in favorites.keys()) name]
			}));
		} catch (e:Dynamic) {
			log("could not save prefs.json: " + e);
		}
	}
}
