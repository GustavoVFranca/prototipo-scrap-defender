class_name UpgradeData
extends Resource

@export var id: StringName
@export var title: String
@export_multiline var description: String
@export var prerequisite: UpgradeData
@export var levels: Array[UpgradeLevel] = []
@export var bonus_text: String
