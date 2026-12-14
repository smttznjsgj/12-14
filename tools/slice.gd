extends SceneTree

func _init():
 var root=OS.get_cmdline_user_args()[0]+"/"
 for sheet in ["cast","forest","village","girl","poses","interface"]:
  var source=Image.load_from_file(root+"source/"+sheet+".png")
  if source==null:
   continue
  for i in 16:
   var piece=source.get_region(Rect2i(int(i%4*313.5),int(floor(i/4.0)*313.5),313,313))
   var mask=BitMap.new()
   mask.create_from_image_alpha(piece,0.32)
   var bounds=mask.convert_to_image().get_used_rect().grow(2).intersection(Rect2i(0,0,313,313))
   if sheet=="girl" and i==0:
    piece.save_png(root+"game/art/icon.png")
   piece.get_region(bounds).save_png(root+"game/art/"+sheet+str(i)+".png")
 quit()
