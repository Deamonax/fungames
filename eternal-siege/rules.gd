extends RefCounted

const TOWERS = [
	{"name":"Archer","color":"e5c27b","cost":75,"range":4.3,"damage":19.0,"rate":0.65,"desc":"Precision / fast","paths":["Marksman","Volley"],"tips":["Long range, armor pierce","Two targets per attack"]},
	{"name":"Cannon","color":"ef9865","cost":110,"range":4.0,"damage":42.0,"rate":1.55,"desc":"Splash / shatter","paths":["Siege","Cluster"],"tips":["Heavy armor damage","Larger blast radius"]},
	{"name":"Frost","color":"81d8f6","cost":90,"range":3.8,"damage":13.0,"rate":0.95,"desc":"Slow / freeze","paths":["Permafrost","Ice Lance"],"tips":["Longer, stronger slow","More damage to slowed foes"]},
	{"name":"Storm","color":"cfb0ff","cost":105,"range":4.1,"damage":22.0,"rate":1.05,"desc":"Chain / shock","paths":["Tempest","Overload"],"tips":["Chains to more foes","Bonus damage to frozen"]},
	{"name":"Inferno","color":"ff7555","cost":100,"range":3.6,"damage":17.0,"rate":0.65,"desc":"Burn / ignite","paths":["Wildfire","Dragonfire"],"tips":["Spreading burn","High direct damage"]},
	{"name":"Venom","color":"a4e47a","cost":90,"range":4.0,"damage":10.0,"rate":0.65,"desc":"Stacking poison","paths":["Plague","Corrosion"],"tips":["More poison stacks","Breaks enemy armor"]}
]
const FOES = [
	{"name":"Goblin","hp":53.0,"speed":1.85,"gold":9,"armor":0.0,"color":"88a95c","leak":1},
	{"name":"Warg","hp":37.0,"speed":3.0,"gold":9,"armor":0.0,"color":"a57662","leak":1},
	{"name":"Iron Troll","hp":155.0,"speed":1.15,"gold":18,"armor":0.52,"color":"697e89","leak":2},
	{"name":"Wisp","hp":68.0,"speed":2.35,"gold":12,"armor":0.1,"color":"a3b8f3","leak":1},
	{"name":"Shaman","hp":115.0,"speed":1.5,"gold":18,"armor":0.05,"color":"af79d0","leak":2},
	{"name":"Broodling","hp":83.0,"speed":1.9,"gold":11,"armor":0.0,"color":"c5a36d","leak":1},
	{"name":"Shield Guard","hp":180.0,"speed":1.4,"gold":20,"armor":0.34,"color":"79a8a5","leak":2},
	{"name":"Ash Dragon","hp":170.0,"speed":2.2,"gold":22,"armor":0.05,"color":"e58063","leak":2},
	{"name":"Hydra","hp":1350.0,"speed":0.72,"gold":150,"armor":0.18,"color":"72bba2","leak":6},
	{"name":"Void Colossus","hp":2150.0,"speed":0.78,"gold":250,"armor":0.3,"color":"b296e7","leak":9}
]
const RELICS = [
	{"name":"Stormheart","desc":"Storm chains +2; shock lasts longer."},
	{"name":"Winter Crown","desc":"Frost slows harder; shatter bonus +40%."},
	{"name":"Phoenix Ember","desc":"Burning poison bursts deal +50%."},
	{"name":"Golden Oath","desc":"Earn 15% more kill gold."},
	{"name":"Hero's Pact","desc":"Hero cooldowns recover 30% faster."},
	{"name":"Wardstone","desc":"Restore 5 lives and gain 60 gold."},
	{"name":"Eagle Eye","desc":"All tower ranges +12%."},
	{"name":"Black Powder","desc":"Cannon blast radius +35%."}
]
const WAVE_NAMES = ["First scouts","Warg rush","Iron vanguard","Split assault","Spirit swarm","The healing host","Brood tide","Shield wall","Winged invasion","HYDRA","Twin fronts","Armored legion","Flying terror","Poisoned tide","Shaman convoy","Iron and wings","Relentless horde","Shielded shamans","Last stand","VOID COLOSSUS"]
static func wave(n: int) -> Array:
	var roster = [
		[0],[0,1],[0,2],[0,1,2],[3,1],[0,4,2],[5,1,3],[6,2,0],[7,3,1],[8,0,1],
		[0,2,3,5],[2,6,4],[7,3,7],[5,5,4,1],[4,6,2],[2,7,6],[1,5,3,0],[6,4,6,2],[7,2,4,5],[9,6,7,4]]
	var arr = roster[mini(n-1,19)]
	var out: Array = []
	var count = mini(48,8+n*2)
	for i in range(count):
		var k = arr[i%arr.size()]
		if k>=8 and i!=0: k = arr[1+i%(arr.size()-1)]
		var route = 0 if n<4 else i%2
		out.append({"kind":k,"route":route})
	return out
static func upgrade_cost(kind: int,level: int) -> int:
	return roundi(TOWERS[kind].cost*(0.78 if level==1 else 1.28))
static func health(kind: int,n: int,mode: int) -> float:
	var scale = 1.0+0.075*(n-1)+0.0035*pow(n-1,2)
	return FOES[kind].hp*scale*[0.82,1.0,1.25][mode]

static func mastery_cost(rank: int) -> int:
	return [240,420,650][clampi(rank,0,2)]
