extends SceneTree

const SHEETS=["birchland","settlement","strays"]
const GRID=[0,313,627,940,1254]

func _init():
 if OS.get_cmdline_user_args().is_empty():
  push_error("Pass the project checkout path after --.")
  quit(1)
  return
 var checkout=OS.get_cmdline_user_args()[0]
 for name in SHEETS:
  var source=Image.load_from_file(checkout.path_join("source/v003/"+name+".png"))
  if source==null or source.get_size()!=Vector2i(1254,1254):
   push_error("Invalid source sheet: "+name)
   quit(1)
   return
  for index in 16:
   var row=index/4
   var column=index%4
   var columns=[0,313,627,921,1254] if name=="strays" and row==2 else GRID
   var origin=Vector2i(columns[column],GRID[row])
   var size=Vector2i(columns[column+1]-origin.x,GRID[row+1]-origin.y)
   var tile=source.get_region(Rect2i(origin,size))
   var mask=BitMap.new()
   mask.create_from_image_alpha(tile,.39)
   var bounds=mask.convert_to_image().get_used_rect().grow(2).intersection(Rect2i(Vector2i.ZERO,size))
   var path=checkout.path_join("game/art/"+name+str(index)+".png")
   if tile.get_region(bounds).save_png(path)!=OK:
    push_error("Could not save "+path)
    quit(1)
    return
 quit()
