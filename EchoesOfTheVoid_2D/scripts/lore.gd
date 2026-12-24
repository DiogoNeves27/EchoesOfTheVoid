class_name Lore
## What happened on each planet, in three parts. A part opens once enough of the planet has been seen.

const OPENS := [15, 40, 70]  # percent of the planet seen
const PAST := {
	"ruins": ["Eight gates, one for each road of the pilgrims. All of them open inward.", "The pools were dry until the choir stopped singing. Nobody carried the water in.", "The king they buried here had asked not to be."],
	"rime": ["The outpost was built on open sea, in summer. That was the last summer.", "Its stoves still burn. The ice came from below, not from the sky.", "The Matriarch is keeping something asleep. The cold is for that."],
	"dunes": ["The wreck fell out of a clear sky with its lamps lit and nobody aboard.", "Every dome has a door, and every door was bricked up from the outside.", "The sand turns where it has been fed. The town knew when to feed it."],
	"city": ["The traffic has run by itself for ninety years. It is never late.", "The towers were sold before they had floors. The lights are painted on.", "The last law passed here forbids leaving. The Magistrate still upholds it."],
	"bloom": ["The shrine is younger than the trees that have grown through it.", "Its gardeners stopped cutting when the cut stems began to close by themselves.", "The spores carry names. The forest has been calling for its gardeners."],
	"ember": ["The refinery makes nothing. It only keeps the fire from going down.", "The last shift signed in and never out. The belts are still set to their pace.", "What is under the lava pays in heat, and it has begun to ask for more."],
	"tide": ["Forty platforms were chained together. The charts now show twenty-two.", "The crew logged a second station beneath them, with the same number of lamps.", "The storm has stood over one spot since the day they lowered the bell."],
	"rift": ["The base was dug to study a hole. The hole is older than the rock around it.", "Every gate leads to another gate. One was built with no partner.", "Something came through that one, made of whatever had been thrown in."],
	"steppe": ["The masts flew kites once, so that riders could read the wind a day ahead.", "The riders are in the barrows, saddled, all facing the same way.", "The Stag was the wind they rode. It is still waiting to be mounted."],
	"hive": ["The first cells were built by people, as housing. The wax liked the plan.", "The honey keeps what sinks in it. Some of the figures inside look up.", "There is no queen. The Regent rules for one who never hatched."],
	"thunder": ["The coils were raised to feed a city that was never built.", "Its engineers found that the storm answers when it is struck back.", "The Conductor is on the last page of a very long piece."],
	"marrow": ["Miners came for the bone and followed the tunnels in. The tunnels were veins.", "It died on its feet, defending something behind it. That way lies Nadir.", "Three hearts still beat. The King was the small thing that nested in the fourth."],
	"orrery": ["The clock was right for a thousand years. Then somebody asked it when it would end.", "The hands have slowed ever since, a little more every day.", "The Horologe takes its missing hours from whoever walks across the dial."],
	"archive": ["It began as one shelf, for the names of the drowned.", "The ink spilled in a single night, only over the chapters on what comes last.", "The Redactor was hired to remove one word. It has not found it yet."],
	"glass": ["The panes were poured from desert sand to hold the light of a dying sun.", "The light never left. It walks from lens to lens and is hotter each time.", "The gardeners looked straight at it. They are the figures in the windows."],
	"nadir": ["The lamps are older than anybody who lights them.", "Every wall here faces outward, against something coming from the other worlds.", "The eclipse is not falling on this place. It started here, as a shelter."]}


static func told(save: Save, planet: int) -> int:
	return OPENS.filter(func(n: int) -> bool: return Legacy.charted(save, planet) >= n).size()
