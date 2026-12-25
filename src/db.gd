class_name DB
# Every mutation changes what your body does. "at" is [parent, parent level needed].
const U = {
	"arms": {"n": "Arms", "max": 8, "c": 700, "g": 1.75, "at": [], "p": [195, 118], "d": ["You have one weak arm", "%d dead arms, all grabbing and tearing"]},
	"frenzy": {"n": "Blood frenzy", "max": 4, "c": 4200, "g": 2.7, "at": ["arms", 2], "p": [195, 48], "d": ["A full limb meter drives you mad for 5 seconds", "Frenzy lasts %d seconds and needs fewer limbs"]},
	"hooks": {"n": "Meat hooks", "max": 3, "c": 3200, "g": 4.6, "at": ["arms", 1], "p": [108, 92], "d": ["Your arms only sometimes tear people", "Hooks rip a limb off nearly everyone you grab", "Half the time, two arms grab the same person and tear them in two", "Two arms pull people into pieces instead of halves"]},
	"fling": {"n": "Butcher's throw", "max": 3, "c": 16000, "g": 4.2, "at": ["hooks", 2], "p": [40, 48], "d": ["Torn bodies drop", "Torn halves are hurled at the crowd and knock people flat", "A thrown body kills whoever it hits", "Thrown bodies plough through a whole row"]},
	"crawl": {"n": "Crawlers", "max": 4, "c": 22000, "g": 3.4, "at": ["hooks", 2], "p": [38, 142], "d": ["Torn people die", "Up to %d torn torsos drag themselves off to kill for you"]},
	"musk": {"n": "Musk", "max": 8, "c": 5200, "g": 1.95, "at": ["arms", 2], "p": [62, 226], "d": ["A thin crowd", "You reek of the dead, and %d%% more people come to look"]},
	"gut": {"n": "Fat gut", "max": 10, "c": 1500, "g": 1.85, "at": ["arms", 1], "p": [195, 398], "d": ["Every body is worth 100%%", "Your belly splits wider. Every body is worth %d%% and swells you more"]},
	"maw": {"n": "Maws", "max": 4, "c": 6000, "g": 2.9, "at": ["gut", 1], "p": [106, 372], "d": ["You swallow people whole", "%d mouths rip open in you and chew people alive, legs first"]},
	"tongue": {"n": "Tongue", "max": 4, "c": 26000, "g": 2.8, "at": ["maw", 2], "p": [36, 316], "d": ["No tongue", "A tongue lashes out by itself and drags in %d at a time"]},
	"ribs": {"n": "Open ribs", "max": 4, "c": 9000, "g": 2.8, "at": ["gut", 2], "p": [128, 452], "d": ["Soft all over", "Ribs burst out. %d people hang impaled on you and pay double when you burst"]},
	"slime": {"n": "Slime", "max": 5, "c": 8000, "g": 2.2, "at": ["gut", 2], "p": [262, 452], "d": ["You drag yourself along", "Slide %d%% faster", "Slide %d%% faster. People slip and fall in your trail"]},
	"heart": {"n": "Second heart", "max": 6, "c": 12000, "g": 2.1, "at": ["gut", 3], "p": [286, 376], "d": ["You last 26 seconds", "A stolen heart hammers inside you. You last %d seconds"]},
	"again": {"n": "Second stomach", "max": 5, "c": 30000, "g": 2.4, "at": ["heart", 1], "p": [350, 436], "d": ["Eating only makes you fatter", "Eating %d people buys another second. Each one costs more than the last"]},
	"burst": {"n": "Last breath", "max": 4, "c": 45000, "g": 2.7, "at": ["heart", 2], "p": [354, 330], "d": ["You burst and it is over", "Lumps of you fly off and burst again, %d times"]},
	"bile": {"n": "Bile sac", "max": 6, "c": 2600, "g": 1.95, "at": ["arms", 1], "p": [284, 92], "d": ["You can vomit now and then", "Bile fills %d%% faster and reaches further"]},
	"splash": {"n": "Contagion", "max": 5, "c": 9000, "g": 2.5, "at": ["bile", 1], "p": [352, 48], "d": ["Guts leap through 3 people in a row", "Guts leap through %d people in a row, and start to split"]},
	"shard": {"n": "Shrapnel", "max": 3, "c": 38000, "g": 3.4, "at": ["splash", 2], "p": [354, 140], "d": ["They pop into meat", "Each pop fires %d bones that skewer people"]},
	"pool": {"n": "Acid", "max": 3, "c": 18000, "g": 3.1, "at": ["bile", 2], "p": [348, 234], "d": ["Vomit dries", "Vomit stays for %d seconds and melts people down to the bone"]},
	"scream": {"n": "Howl", "max": 3, "c": 30000, "g": 3.3, "at": ["bile", 3], "p": [276, 178], "d": ["You gurgle", "Vomiting comes with a howl that freezes people in terror", "The howl bursts some of their heads", "The howl bursts most of their heads"]},
}
static func text(k: String, l: int) -> String:
	var u = U[k]; var s: String = u.d[min(l, u.d.size() - 1)]
	if k == "slime" and l >= 3: s = u.d[2]
	elif k == "slime" and l > 0: s = u.d[1]
	var v = 0
	match k:
		"arms": v = 1 + l
		"frenzy": v = 5 + l
		"crawl": v = crawlers(l)
		"musk": v = 11 * l
		"gut": v = int(round(100 * worth(l)))
		"maw": v = maws(l)
		"tongue": v = 1 + 2 * l
		"ribs": v = spikes(l)
		"slime": v = 12 * l
		"heart": v = 26 + 4 * l
		"again": v = every(l)
		"burst": v = 5 + 5 * l
		"bile": v = 30 * l
		"splash": v = 3 + 3 * l
		"shard": v = 3 + 2 * l
		"pool": v = 3 + 3 * l
	return (s % v) if s.contains("%d") else s.replace("%%", "%")
static func worth(l): return pow(1.28, l)
static func maws(l): return [0, 1, 2, 4, 6][l]
static func spikes(l): return [0, 4, 8, 14, 20][l]
static func crawlers(l): return [0, 3, 6, 10, 15][l]
static func every(l): return [0, 26, 21, 17, 14, 11][l]
static func fmt(v: float) -> String:
	if v < 1000.0: return "%d kg" % int(v)
	if v < 1e6: return ("%.1f tonnes" if v < 1e5 else "%.0f tonnes") % (v / 1000.0)
	if v < 1e9: return ("%.1f kilotonnes" if v < 1e8 else "%.0f kilotonnes") % (v / 1e6)
	if v < 1e12: return ("%.1f megatonnes" if v < 1e11 else "%.0f megatonnes") % (v / 1e9)
	return "%.1f gigatonnes" % (v / 1e12)
static var E := 2.5
static func price(k: String, l: int) -> float: # the curve that paces the whole game
	var r = U[k].c * pow(U[k].g, l) / 700.0; var v = 700.0 * pow(r, E) * pow(maxf(1.0, r / 12.0), 0.95); var q = pow(10.0, floor(log(v) / log(10.0)) - 1.0); return round(v / q) * q
