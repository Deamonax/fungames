extends RefCounted

const DIFFICULTY = [0.75,1.0,1.28,1.60]
const WEAPONS = [
	{"name":"CARBINE","desc":"Balanced all-round fire","damage":8.0,"interval":0.24,"reach":33.0,"area":0.0,"splash":0.0,"color":"ffdb91"},
	{"name":"SCATTERGUN","desc":"Wide burst, short range","damage":20.0,"interval":0.48,"reach":13.0,"area":2.2,"splash":0.6,"color":"ffd195"},
	{"name":"ROTARY GUN","desc":"Fast fire, weak vs armor","damage":5.5,"interval":0.105,"reach":30.0,"area":0.0,"splash":0.0,"color":"ffb66c"},
	{"name":"ROCKET POD","desc":"Explosive splash, slow fire","damage":30.0,"interval":0.75,"reach":32.0,"area":3.0,"splash":0.72,"color":"ff805b"},
	{"name":"HELLFIRE","desc":"Burning area, close range","damage":10.0,"interval":0.24,"reach":12.5,"area":2.3,"splash":0.40,"color":"ff7040"},
	{"name":"TESLA ARC","desc":"Chains to three monsters","damage":14.0,"interval":0.37,"reach":24.0,"area":0.0,"splash":0.0,"color":"79ddff"},
	{"name":"RAIL LANCE","desc":"Pierces lines and armor","damage":45.0,"interval":0.80,"reach":43.0,"area":0.0,"splash":0.0,"color":"e5adff"},
	{"name":"CRYO CANNON","desc":"Freezes nearby enemies","damage":11.0,"interval":0.33,"reach":27.0,"area":2.7,"splash":0.45,"color":"a4efff"}
]
const ENEMIES = [
	{"name":"CRAWLER","hp":34.0,"speed":3.5,"radius":1.1,"hit":0.28,"score":50},
	{"name":"IRON BRUTE","hp":160.0,"speed":2.1,"radius":1.8,"hit":0.45,"score":130},
	{"name":"SIEGE MACHINE","hp":2200.0,"speed":1.6,"radius":3.0,"hit":0.5,"score":1800},
	{"name":"RAZOR STALKER","hp":30.0,"speed":6.2,"radius":1.3,"hit":0.35,"score":80},
	{"name":"ACID SPITTER","hp":105.0,"speed":3.0,"radius":1.2,"hit":0.3,"score":150},
	{"name":"BLOAT BOMB","hp":83.0,"speed":3.8,"radius":3.0,"hit":0.55,"score":110},
	{"name":"WINGED REAPER","hp":85.0,"speed":5.0,"radius":1.5,"hit":0.35,"score":130},
	{"name":"VOID EYE","hp":180.0,"speed":2.5,"radius":1.8,"hit":0.40,"score":220},
	{"name":"HIVE QUEEN","hp":1700.0,"speed":1.8,"radius":4.0,"hit":0.5,"score":2200}
]
static func pressure(time: float, size: int, mode: int) -> float:
	return DIFFICULTY[mode]*(1.0+time*0.010+pow(time/130.0,1.35)*0.45)*(1.0+minf(0.8,maxi(0,size-5)*0.019))
static func squad_efficiency(size: int) -> float:
	return 1.0/(1.0+maxi(0,size-5)*0.032)
static func recruit_cap(size: int) -> int:
	return maxi(2,7-floori(size/8.0))
static func crate_hp(kind: int,time: float,size: int) -> float:
	return [48.0,78.0,64.0][kind]*(1.0+maxi(0,size-4)*0.055+time*0.005)
static func resistance(kind: int,weapon: int) -> float:
	if kind==1 or kind==2:
		return 1.45 if weapon==6 else (1.12 if weapon==3 else 0.57)
	if kind==6: return 1.25 if weapon==5 or weapon==7 else 0.85
	if kind==5: return 1.3 if weapon==4 or weapon==3 else 1.0
	if kind==7: return 1.3 if weapon==6 else 0.8
	return 1.0
static func upgrade_info(id: int) -> Dictionary:
	if id<WEAPONS.size(): return WEAPONS[id]
	return [
		{"name":"REINFORCEMENTS","desc":"Add soldiers now"},
		{"name":"AMMUNITION","desc":"Increase damage, bounded stacking"},
		{"name":"BODY ARMOR","desc":"Reduce damage from area attacks"},
		{"name":"FAST RELOAD","desc":"Improve firing cadence"}
	][id-8]
