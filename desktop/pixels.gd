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
