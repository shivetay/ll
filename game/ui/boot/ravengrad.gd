extends Control

## Panorama na siatce 420 × 168. Numery dzielnic odpowiadają kolejności na mapie.
var night := true
const ROOFS := ["394047","95472e","547370","73634d","a46637","444f60","34716d","783949"]


func _box(x: int,y: int,w: int,h: int,ink: String) -> void:
	draw_rect(Rect2(x,y,w,h),Color(ink))


func _house(x: int, y: int, w: int, height: int, roof: String, kind: int) -> void:
	var top := y - height
	var rise := 8 if kind != 3 else 17
	_box(x-2,y,w+6,3,"161c21")
	_box(x,top,w,height,"9b7955")
	_box(x+w-6,top,6,height,"534037")
	for k in range(1,w,7):
		_box(x+k,top,1,height,"463430")
	for k in range(top+2,y-3,7):
		_box(x,k-2,w,1,"47332b")
		for col in range(x+3,x+w-2,7):
			_box(col,k,3,4,"292427")
			_box(col,k+1,2,2,"ffcc69" if night else "684735")
	_box(x+w/2-2,y-6,5,6,"2c2020")
	_box(x+w/2-1,y-5,2,5,"50312a")
	_box(x+w-5,top-rise,3,rise,"513f37")
	for j in rise:
		var d := int((w+4)*j/(rise*2))
		_box(x-2+d,top-j,w+4-2*d,1,roof)
		_box(x-2+d,top-j,2,1,"c68b55")
		_box(x+w-d,top-j,2,1,"342c2c")
	_box(x-2,top,w+4,2,"362628")
	if kind == 3:
		_box(x+w/2,top-rise-6,1,7,"ccab6b")
		_box(x+w/2+1,top-rise-6,6,3,"a83a28")
	if kind == 4:
		for i in 6:
			_box(x+3*i,y-10,3,4,"bb4431" if i%2 else "ecd2a2")
		_box(x,y-5,19,3,"7b492e")


func _draw() -> void:
	_box(0,0,420,168,"182928" if night else "414939")
	for i in 700:
		_box((i*59)%418,(i*31+i*i)%167,2,1,"32433a" if night else "55604b")
	for y in 168:
		var x := 199 + roundi(sin(y*0.078)*8)
		_box(x,y,21,1,"396066")
		_box(x+1,y,18,1,"1b414c")
		_box(x+(y*7)%16,y,3,1,"527777")
	for y in [40,124]:
		_box(0,y-3,420,8,"514738")
		_box(0,y-1,420,4,"746046")
		_box(186,y-5,47,12,"302821")
		for k in 15:
			_box(187+3*k,y-4,2,10,"987247")
	for i in 8:
		var x := 50+105*(i%4)
		var y := 42+84*(i/4)
		_box(x-28,y-7,54,13,"755639")
		_house(x-33,y-2,15,12,"564539",0)
		_house(x+14,y-4,14,13,"54413b",0)
		_house(x-13,y,26,17,ROOFS[i],i)
		if i in [3,5,6]:
			_house(x-21,y+2,11,22,ROOFS[i],3)
			_house(x+11,y+2,11,22,ROOFS[i],3)
		if i == 2:
			_box(x+3,y-31,5,14,"594030")
			_box(x+3,y-32,5,2,"e38239")
		for side in [-1,1]:
			_box(x+side*35,y-5,1,8,"211d1d")
			_box(x+side*35-1,y-6,3,3,"e8a34b")
