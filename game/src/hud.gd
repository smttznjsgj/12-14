extends Control

@onready var health: TextureProgressBar=$Survival/Health
@onready var warmth: TextureProgressBar=$Survival/Warmth
@onready var health_text: Label=$Survival/HealthText
@onready var temperature_text: Label=$Survival/TemperatureText
@onready var meat_text: Label=$Survival/MeatText
@onready var eat_hint: Label=$Survival/EatHint
@onready var snow: TextureRect=$Survival/Snow
@onready var encounter: Control=$Encounter
@onready var boss_health: TextureProgressBar=$Encounter/Health

const EMBER=Color("f6ca75")
const ICE=Color("87c7d8")
const BLOOD=Color("d94e3e")

func display(snapshot: Dictionary, enemy: Dictionary, cold: int, glows: bool, eat_key: String, portions: int):
 health.value=snapshot.hp
 warmth.value=snapshot.heat*.001
 health_text.text=str(snapshot.hp)
 temperature_text.text=str(ceili(warmth.value))+"%"
 meat_text.text="×  "+str(portions)
 eat_hint.text=eat_key+"  进食" if portions>0 else ""
 warmth.tint_progress=EMBER if glows else ICE
 snow.modulate.a=.66 if cold==0 else 1.0
 encounter.visible=not enemy.is_empty()
 if encounter.visible:
  boss_health.value=enemy.hp
  boss_health.tint_progress=EMBER if glows else BLOOD
