extends Control

var FishDB: SQLite
@export var SQLController : Control

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	FishDB = SQLite.new()
	FishDB.foreign_keys = true
	FishDB.verbosity_level = SQLite.QUIET
	FishDB.path = "res://FishDB.db"
	FishDB.open_db()
	SQLController.FishDB = FishDB
	
	FishDB.query("SELECT name FROM sqlite_master WHERE name <> 'sqlite_sequence'")
	while FishDB.query_result:
		for Table in FishDB.query_result:
			FishDB.drop_table(Table["name"])
			FishDB.query("SELECT name FROM sqlite_master WHERE name <> 'sqlite_sequence'")
	
	var FishTable = {
		"FishID" : {"data_type":"int", "primary_key":true, "not_null":true, "auto_increment":true},
		"FishName" : {"data_type":"text", "not_null":true},
		"FishLocation" : {"data_type":"text", "not_null":true},
		"FishAvgSize" : {"data_type":"real", "not_null":true},
		"FishMinSize" : {"data_type":"real", "not_null":true},
		"FishMaxSize" : {"data_type":"real", "not_null":true},
		"FishAvgWeight" : {"data_type":"real", "not_null":true},
		"FishMinWeight" : {"data_type":"real", "not_null":true},
		"FishMaxWeight" : {"data_type":"real", "not_null":true},
		"FishRarity" : {"data_type":"text", "not_null":true, "default":"F"},
		"FishSwimType" : {"data_type":"text", "not_null":true, "default":"Normal"},
		"FishSprite" : {"data_type":"BLOB"},
		"MaxSize" : {"data_type":"real", "default":0.0},
		"MaxWeight" : {"data_type":"real", "default":0.0},
		"NumberCaught" : {"data_type":"int", "default":0}
	}
	FishDB.create_table("Fish", FishTable)
	
	var Eel = {
		"FishName" : "Eel",
		"FishLocation" : "Lake",
		"FishAvgSize" : 36,
		"FishMinSize" : 24,
		"FishMaxSize" : 60,
		"FishAvgWeight" : 3,
		"FishMinWeight" : 1,
		"FishMaxWeight" : 10,
		"FishRarity" : "B",
		"FishSwimType" : "Normal"
	}
	FishDB.insert_row("Fish", Eel)
	
	

	var IngredientTable = {
		"IngredientID" : {"data_type":"int", "primary_key":true, "not_null":true, "auto_increment":true},
		"IngredientName" : {"data_type":"text", "not_null":true}
	}
	FishDB.create_table("Ingredient", IngredientTable)
	
	var Tomato = {
		"IngredientName" : "Tomato"
	}
	FishDB.insert_row("Ingredient", Tomato)



	var FishStorageTable = {
		"FishStorageID" : {"data_type":"int", "primary_key":true, "not_null":true, "auto_increment":true},
		"FishID" : {"data_type":"int", "not_null":true, "foreign_key":"Fish.FishID"},
		"FishSize" : {"data_type":"int", "not_null":true},
		"FishWeight" : {"data_type":"real", "not_null":true}
	}
	FishDB.create_table("FishStorage", FishStorageTable)



	var InventoryTable = {
		"InventoryID" : {"data_type":"int", "primary_key":true, "not_null":true, "auto_increment":true},
		"IngredientID" : {"data_type":"int", "not_null":true, "foreign_key":"Ingredient.IngredientID"},
		"IngredientQuality" : {"data_type":"text", "not_null":true},
		"IngredientWeight" : {"data_type":"real", "not_null":true}
	}
	FishDB.create_table("Inventory", InventoryTable)
	
	var InventoryItem1 = {
		"IngredientID" : 1,
		"IngredientQuality" : "Fresh",
		"IngredientWeight" : 10
	}
	FishDB.insert_row("Inventory", InventoryItem1)
	
	
	
	var CookeryTable = {
		"CookeryID" : {"data_type":"int", "primary_key":true, "not_null":true, "auto_increment":true},
		"FishID" : {"data_type":"int", "not_null":true, "foreign_key":"Fish.FishID"},
		"IngredientID" : {"data_type":"int", "not_null":true, "foreign_key":"Ingredient.IngredientID"},
		"Method" : {"data_type":"text", "not_null":true},
		"WeightRequired" : {"data_type":"real", "not_null":true},
		"WeightProduced" : {"data_type":"real", "not_null":true}
	}
	FishDB.create_table("Cookery", CookeryTable)
	
	var EelTail = {
		"FishID" : 1,
		"IngredientID" : 1,
		"Method" : "Stove",
		"WeightRequired" : 3.5,
		"WeightProduced" : 0.2
	}
	FishDB.insert_row("Cookery", EelTail)
	
	
	
	var RecipeTable = {
		"RecipeID" : {"data_type":"int", "primary_key":true, "not_null":true, "auto_increment":true},
		"RecipeName" : {"data_type":"text", "not_null":true},
		"RecipeEffect" : {"data_type":"text", "not_null":true},
		"NumberCompleted" : {"data_type":"int", "not_null":true},
		"CurrentAmount" : {"data_type":"int", "not_null":true}
	}
	FishDB.create_table("Recipe", RecipeTable)
	
	var TomatoSoup = {
		"RecipeName" : "Tomato Soup",
		"RecipeEffect" : "Tomato Powers",
		"NumberCompleted" : 0,
		"CurrentAmount" : 0
	}
	FishDB.insert_row("Recipe", TomatoSoup)



	var RecipeIngredientsTable = {
		"RecipeIngredientsID" : {"data_type":"int", "primary_key":true, "not_null":true, "auto_increment":true},
		"RecipeID" : {"data_type":"int", "not_null":true, "foreign_key":"Recipe.RecipeID"},
		"IngredientID" : {"data_type":"int", "not_null":true, "foreign_key":"Ingredient.IngredientID"},
		"WeightRequired" : {"data_type":"real", "not_null":true}
	}
	FishDB.create_table("RecipeIngredients", RecipeIngredientsTable)
	
	var TomatoSoupIngredients = {
		"RecipeID" : 1,
		"IngredientID" : 1,
		"WeightRequired" : 5
	}
	FishDB.insert_row("RecipeIngredients", TomatoSoupIngredients)
	
	
