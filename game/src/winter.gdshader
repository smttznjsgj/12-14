shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene: hint_screen_texture, filter_linear, repeat_disable;
uniform float cold;
uniform float corruption;
uniform float moment;
uniform float wound;
uniform bool calm;

float hash(vec2 p){
 return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);
}
void fragment(){
 vec2 q=SCREEN_UV;
 vec2 z=2.0*q-1.0;
 float edge=smoothstep(0.30,1.42,length(z));
 float ice=smoothstep(0.60,1.32,max(abs(z.x),abs(z.y))+.21*edge);
 float dust=hash(floor(q*vec2(720.,405.)));
 float irregular=hash(floor(q*vec2(220.,125.)));
 vec3 c=texture(scene,q).rgb;
 if(!calm && corruption>=3.){
  float offset=(.001+.001*sin(moment*1.2+q.y*14.))*edge;
  c.r=texture(scene,q+vec2(offset,0.)).r;
  c.b=texture(scene,q-vec2(offset,0.)).b;
 }
 if(!calm && cold>2.){
  vec2 s=vec2(.0045,.008)*ice;
  vec3 mist=(texture(scene,q+s).rgb+texture(scene,q-s).rgb+texture(scene,q+vec2(s.x,-s.y)).rgb+texture(scene,q+vec2(-s.x,s.y)).rgb)*.25;
  c=mix(c,mist,ice*.8);
 }
 c*=mix(vec3(1.),vec3(.45,.55,.68),edge*.68);
 c=mix(c,vec3(.32,.055,.09),edge*corruption*.095);
 c=mix(c,vec3(.86,.92,.98),ice*cold*(.10+.12*dust+.08*irregular));
 c=mix(c,vec3(.63,.11,.06),wound*edge);
 COLOR=vec4(c+(dust-.5)*.024,1.);
}
