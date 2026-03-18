extends Control

var FishDB: SQLite
@export var Item: PackedScene
@export var RecipeButton: PackedScene
@export var FishStorageVisualBox: Control
@export var RecipeVisualBox: Control
@export var IngredientsVisualBox: Control
@export var FishPreparationsVisualBox: Control
@export var MealsVisualBox: Control


func _on_area_2d_area_entered(area: Area2D) -> void:
	FishDB.query("SELECT FishMaxSize, FishMinSize, FishMinWeight, FishMaxWeight FROM Fish
	WHERE FishID = 1")
	print(FishDB.query_result)
	var CaughtFish = {
		"FishID" : 1,
		"FishSize" : snapped(randf_range(FishDB.query_result[0]["FishMinSize"], FishDB.query_result[0]["FishMaxSize"]), 0.01),
		"FishWeight" : snapped(randf_range(FishDB.query_result[0]["FishMinWeight"], FishDB.query_result[0]["FishMaxWeight"]), 0.01)
	}
	FishDB.insert_row("FishStorage", CaughtFish)
	
	area.get_parent().queue_free()



#Fish Storage Button
func _on_button_pressed() -> void:
	FishDB.query("SELECT FishName, FishWeight, FishSize FROM Fish
	JOIN FishStorage ON Fish.FishID = FishStorage.FishID")
	var TextString: String
	for i in FishStorageVisualBox.get_child_count():
		FishStorageVisualBox.remove_child(FishStorageVisualBox.get_child(0))
	for i in FishDB.query_result:
		var I = Item.instantiate()
		FishStorageVisualBox.add_child(I)
		TextString = "Name: " + i["FishName"] + "    Weight: " + str(i["FishWeight"]) + "    Size: " + str(i["FishSize"])
		I.TextDisplay.text = TextString
		#print(TextString)



func _on_recipes_button_pressed() -> void:
	FishDB.query("SELECT RecipeName, IngredientName, WeightRequired, Ingredient.IngredientID, Recipe.RecipeID FROM Recipe
	JOIN RecipeIngredients ON Recipe.RecipeID = RecipeIngredients.RecipeID
	JOIN Inventory ON RecipeIngredients.IngredientID = Inventory.IngredientID
	JOIN Ingredient ON RecipeIngredients.IngredientID = Ingredient.IngredientID
	WHERE RecipeIngredients.WeightRequired <= Inventory.IngredientWeight")
	var TextString: String
	for i in RecipeVisualBox.get_child_count():
		RecipeVisualBox.remove_child(RecipeVisualBox.get_child(0))
	for i in FishDB.query_result:
		var I = RecipeButton.instantiate()
		RecipeVisualBox.add_child(I)
		TextString = "Name: " + i["RecipeName"] + "    Ingredient: " + i["IngredientName"] + "    Amount: " + str(i["WeightRequired"])
		I.text = TextString
		I.connect("pressed", RecipePressed.bind(i["IngredientID"], i["IngredientID"]))
		#print(i["IngredientID"])
	#print(FishDB.query_result)



func _on_ingredients_button_pressed() -> void:
	FishDB.query("SELECT IngredientName, IngredientQuality, IngredientWeight FROM Inventory
	JOIN Ingredient ON Inventory.IngredientID = Ingredient.IngredientID")
	var TextString: String
	for i in IngredientsVisualBox.get_child_count():
		IngredientsVisualBox.remove_child(IngredientsVisualBox.get_child(0))
	for i in FishDB.query_result:
		var I = Item.instantiate()
		IngredientsVisualBox.add_child(I)
		TextString = "Name: " + i["IngredientName"] + "    Quality: " + i["IngredientQuality"] + "    Weight: " + str(i["IngredientWeight"])
		I.TextDisplay.text = TextString



func RecipePressed(Ingredient, Recipe):
	var QueryString: String = "SELECT IngredientWeight, WeightRequired FROM Inventory
	JOIN RecipeIngredients ON Inventory.IngredientID = RecipeIngredients.IngredientID
	WHERE Inventory.IngredientID = ?;"
	var ParamBinding: Array = [Ingredient]
	FishDB.query_with_bindings(QueryString, ParamBinding)
	if FishDB.query_result:
		var WeightRequired = FishDB.query_result[0]["WeightRequired"]
		if FishDB.query_result[0]["IngredientWeight"] > FishDB.query_result[0]["WeightRequired"]:
			QueryString = "SELECT * FROM Inventory
			WHERE IngredientID = ?;"
			FishDB.query_with_bindings(QueryString, ParamBinding)
			var IngredientData = FishDB.query_result[0]
			IngredientData["IngredientWeight"] -= WeightRequired
			var Condition = "IngredientID = " + str(Ingredient)
			FishDB.update_rows("Inventory", Condition, IngredientData)
			
			QueryString = "SELECT * FROM Recipe
			WHERE RecipeID = ?;"
			ParamBinding = [Recipe]
			FishDB.query_with_bindings(QueryString, ParamBinding)
			var RecipeData = FishDB.query_result[0]
			RecipeData["NumberCompleted"] += 1
			RecipeData["CurrentAmount"] += 1
			Condition = "RecipeID = " + str(Recipe)
			FishDB.update_rows("Recipe", Condition, RecipeData)
			
			FishDB.query("SELECT * FROM Recipe, Inventory")
			print(FishDB.query_result)

		elif FishDB.query_result[0]["IngredientWeight"] == FishDB.query_result[0]["WeightRequired"]:
			var Condition = "IngredientID = " + str(Ingredient)
			FishDB.delete_rows("Inventory", Condition)
			
			QueryString = "SELECT * FROM Recipe
			WHERE RecipeID = ?;"
			ParamBinding = [Recipe]
			FishDB.query_with_bindings(QueryString, ParamBinding)
			var RecipeData = FishDB.query_result[0]
			RecipeData["NumberCompleted"] += 1
			RecipeData["CurrentAmount"] += 1
			Condition = "RecipeID = " + str(Recipe)
			FishDB.update_rows("Recipe", Condition, RecipeData)
			
			FishDB.query("SELECT * FROM Recipe")
			print(FishDB.query_result)
			FishDB.query("SELECT * FROM Inventory")
			print(FishDB.query_result)
			
	else:
		print("not enough tomato")


func _on_meals_button_pressed() -> void:
	FishDB.query("SELECT RecipeName, RecipeEffect, NumberCompleted, CurrentAmount 
	FROM Recipe
	WHERE Recipe.CurrentAmount > 0")
	var TextString: String
	for i in MealsVisualBox.get_child_count():
		MealsVisualBox.remove_child(MealsVisualBox.get_child(0))
	for i in FishDB.query_result:
		var I = Item.instantiate()
		MealsVisualBox.add_child(I)
		TextString = "Name: " + i["RecipeName"] + "    
		Recipe Effect: " + i["RecipeEffect"] + "  
		Number Completed: " + str(i["NumberCompleted"]) + "    
		Current Amount: " + str(i["CurrentAmount"])
		I.TextDisplay.text = TextString
	
