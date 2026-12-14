extends SceneTree

# Column margins follow the individual outlines of the generated sheets.
const EDGES={
 "wintermarks":[[0,313,627,940,1254],[0,313,627,940,1254],[0,313,619,939,1254],[0,313,627,940,1254]],
 "wolves":[[0,313,627,940,1254],[0,313,605,940,1254],[0,313,627,937,1254],[0,304,595,944,1254]]
}

func _init():
 var root_dir=OS.get_cmdline_user_args()[0]+"/"
 for sheet in EDGES:
  var source=Image.load_from_file(root_dir+"source/v11/"+sheet+".png")
  for i in 16:
   var row=i/4
   var col=i%4
   var xs=EDGES[sheet][row]
   var ys=[0,313,627,940,1254] if sheet=="wintermarks" else [0,313,620,918,1254]
   var piece=source.get_region(Rect2i(xs[col],ys[row],xs[col+1]-xs[col],ys[row+1]-ys[row]))
   var mask=BitMap.new()
   mask.create_from_image_alpha(piece,.37)
   var bounds=mask.convert_to_image().get_used_rect().grow(2).intersection(Rect2i(Vector2i.ZERO,piece.get_size()))
   piece.get_region(bounds).save_png(root_dir+"game/art/"+sheet+str(i)+".png")
 quit()
