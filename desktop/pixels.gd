extends RefCounted

const COLORS = {
	"#": Color("13162e"), "w": Color("ffedcc"), "o": Color("ef9761"),
	"y": Color("ffce66"), "p": Color("ff8899"), "b": Color("7ed8ff"),
	"g": Color("69e3bf"), "v": Color("b5a2ff"), "s": Color("63719e")
}

const CAT = [
	"   ##          ##   ",
	"  #oo#  ####  #oo#  ",
	"  #op###yyyy###po#  ",
	"  #o#yywywwyyyy#o#  ",
	"  ##yywyy##yyyyy##  ",
	"  #yyyyy#gg#yyyyy#  ",
	" ##oooooy##yooooo## ",
	"#yyyyyyyyyyyyyyyyyy#",
	" ################## ",
	" #oowwwwwwwwwwwwoo# ",
	" #owwwwwwwwwwwwwwo# ",
	" #www##wwwwww##www# ",
	" #www##wwppww##www# ",
	" #wppwww#ww#wwwppw# ",
	"  #wwwwww##wwwwww#  ",
	"   ##wwwwwwwwww##   ",
	"    ##gggggggg##    ",
	"   #ww#ggyygg#ww#   ",
	"   ########## ####  "
]
const ICONS = {
	"star": ["   yy   ","   yy   ","  yyyy  ","yyyyyyyy"," yyyyyy ","  yyyy  "," yy  yy "," y    y "],
	"heat": ["    o   ","   oo   ","  ooyo  "," ooyyoo "," oyyyyo "," oyywyo ","  ywwy  ","   yy   "],
	"pressure": ["  vvvv  "," vv  vv ","vv    vv","v   ww v","v  ww  v","vv ww vv"," vv  vv ","  vvvv  "],
	"fuel": [" yyyyyy "," ywwwwy "," ywwwwy "," yyyyyy "," yyyyyy "," yyyyyy "," yy  yy "," yy  yy "],
	"coin": ["  yyyy  "," ywwyyo ","ywyoyyyo","ywywyyyo","yyywyyyo","yyyoyyyo"," oyyyyo ","  oooo  "],
	"heart": [" pp  pp ","pwwppppp","pwpppppp","pppppppp"," pppppp ","  pppp  ","   pp   "],
	"rods": ["oooooooo"," w  w  w"," o  o  o"," o  o  o"," o  o  o"," y  y  y"," y  y  y"," y  y  y"],
	"flow": ["   b    ","  bbb   ","  bbb   "," bbbbb  ","bwbbbbb ","bwbbbbb "," bbbbb  ","  bbb   "],
	"load": ["   gg   ","g  ggg  ","ggg g  g"," ggwwggg","gggwwgg ","g  g ggg","  ggg  g","   gg   "],
	"bolt": ["    yy  ","   yy   ","  yy    "," yyyyyy ","   yyy  ","   yy   ","  yy    ","  y     "]
}

static func draw(canvas: CanvasItem, name: String, x: int, y: int, scale: int, worried := false):
	var rows = CAT if name == "cat" else ICONS[name]
	for j in rows.size():
		var row = rows[j]
		if worried and j == 13:
			row = " #wppwwww##wwwwppw# "
		if worried and j == 14:
			row = "  #wwwww#ww#wwwww#  "
		for i in row.length():
			if row[i] != " ":
				canvas.draw_rect(Rect2(x+i*scale,y+j*scale,scale,scale),COLORS[row[i]])

const RANK_COLORS = [Color("#1f77b4"),Color("#ff7f0e"),Color("#2ca02c")]

static func rank_star(canvas: CanvasItem, x: int, y: int, scale: int, earned: bool):
	var rows = ICONS["star"]
	for j in rows.size():
		for i in rows[j].length():
			if rows[j][i] == " ":
				continue
			var edge = j == 0 or j == rows.size()-1 or i == 0 or i == rows[j].length()-1
			if not edge:
				edge = rows[j-1][i] == " " or rows[j+1][i] == " " or rows[j][i-1] == " " or rows[j][i+1] == " "
			if earned or edge:
				canvas.draw_rect(Rect2(x+i*scale,y+j*scale,scale,scale),Color("#ffce66") if earned else Color("#52617d"))

static func portrait(canvas: CanvasItem, index: int, x: int, y: int, scale: int, dim := false, rank := 0):
	var skins = [
		["ba805f","edb28b","8b5848"], ["db9b72","f4bd8f","a96850"],
		["d59769","ffd8a0","9d614d"], ["b9825c","e6ac7d","754839"],
		["df9a76","f6c39b","9b604a"], ["e0a184","f5c29d","ac7155"]
	]
	var hair = ["756d73","352828","8d6040","242b37","512d32","b76f43"]
	var shirt = RANK_COLORS[clampi(rank,0,2)]
	var colors = {
		"#":Color("13162e"), "s":Color(skins[index][0]), "l":Color(skins[index][1]), "d":Color(skins[index][2]),
		"h":Color(hair[index]), "r":Color(hair[index]).lightened(0.23), "e":Color("3b2930"),
		"w":Color("f8dfc7"), "g":Color("b1a7a5"), "b":Color("756d73"), "m":Color("aa725b"),
		"p":shirt, "c":shirt.lightened(0.22), "o":shirt.darkened(0.28)
	}
	# All six share the same 17 × 16 canvas, with role-specific faces and rank-colored shirts.
	var faces = [
		[ # Manager: bald, gray beard
			"     #######     ",
			"   ##lllllll##   ",
			"   #lllllllll#   ",
			"  #lllsllllsll#  ",
			"  #lsslllllssl#  ",
			"  #ldbbllbbdl#   ",
			" #sdllellellds#  ",
			" #sdllslslldss#  ",
			"  #smdlldlmsd#   ",
			"   #ggglggg#     ",
			"   #gwwwwwwg#    ",
			"    #ggwwgg#     "
		],
		[ # Operator: dark hair and warm smile
			"      ######     ",
			"    ##rrhhhr#    ",
			"   #hrhhhrhhh#   ",
			"   #hhlssllhh#   ",
			"   #hlsllslsh#   ",
			"  #dsrrllrrsd#   ",
			"  #dlsellselsd#  ",
			"   #sdllsllsd#   ",
			"   #sldssdlss#   ",
			"    #ldwwwdl#    ",
			"     #lsssl#     ",
			"    ##dlll###    "
		],
		[ # Turbineer: swept sandy hair, cheerful expression
			"     #######     ",
			"   ##rrrrrrh#    ",
			"  #rrrhhhhhhh#   ",
			"  #rrhllshhhh#   ",
			"  #hhllllllhh#   ",
			" #sdldllldlsd#   ",
			" #sdellslelsd#   ",
			"  #slllsllls#    ",
			"   #slsslls#     ",
			"   #slwwwls#     ",
			"    #sllls#      ",
			"    ##dls##      "
		],
		[ # AuxOp: dark side-part and round glasses
			"    ########     ",
			"   #rrhhhhhh#    ",
			"  #rrhhhhhhhh#   ",
			"  #hhllllllhh#   ",
			"  #hllsllsllh#   ",
			" #sdeeelleeeds#  ",
			" #sellselslles#  ",
			"  #seeellssee#   ",
			"   #sllsllls#    ",
			"   #slwwwls#     ",
			"    #sllls#      ",
			"    ##dls##      "
		],
		[ # Electrician: auburn bob, side fringe
			"     #######     ",
			"   ##rrhhhhh##   ",
			"  #rrhhhhhhhh#   ",
			"  #hhhrllhhhh#   ",
			"  #hhllllllhh#   ",
			"  #hldllldlhh#   ",
			" #hllsellsellh#  ",
			" #hlllslslllh#  ",
			"  #hlsldlslh#    ",
			"   #hlwwlh#      ",
			"    #slls#       ",
			"    ##dls##      "
		],
		[ # Maintenance: cropped copper hair and moustache
			"      #####      ",
			"   ###rrrrh##    ",
			"   #rrhhhhhh#    ",
			"  #hhllllllhh#   ",
			"  #hllsllsllh#   ",
			" #sdldllldlds#   ",
			" #sdellslelds#   ",
			"  #slllsllls#    ",
			"   #sdlhdls#     ",
			"   #shhhhs#      ",
			"    #lwwl#       ",
			"    ##dls##      "
		]
	]
	var rows: Array = faces[index].duplicate()
	rows.append_array([
		"  ##ccpdsdpcp##  ",
		" #cppccllcppppp# ",
		"#cpppppopppppppp#",
		"#################"
	])
	for j in rows.size():
		for i in rows[j].length():
			var pixel = rows[j][i]
			if pixel != " ":
				var color: Color = colors[pixel]
				if dim:
					color = color.darkened(0.55)
				canvas.draw_rect(Rect2(x+i*scale,y+j*scale,scale,scale), color)
