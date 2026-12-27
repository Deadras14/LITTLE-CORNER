class_name ShopCatalogData
extends RefCounted
## Loads shop/restaurant item catalogs from JSON in res://data/buildings/.

var shop_id: String = ""
var shop_name: String = ""
var items: Array[Dictionary] = []


static func load_from_json(path: String) -> ShopCatalogData:
	var catalog := ShopCatalogData.new()
	if not FileAccess.file_exists(path):
		push_warning("ShopCatalogData: Missing catalog file %s" % path)
		return catalog

	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return catalog
	var text := f.get_as_text()
	f.close()

	var json := JSON.new()
	if json.parse(text) != OK or not (json.data is Dictionary):
		push_warning("ShopCatalogData: Invalid JSON in %s" % path)
		return catalog

	var d := json.data as Dictionary
	catalog.shop_id = str(d.get("shop_id", ""))
	catalog.shop_name = str(d.get("shop_name", "Neighborhood Shop"))
	var raw_items: Variant = d.get("items", [])
	if raw_items is Array:
		for entry in raw_items:
			if entry is Dictionary:
				catalog.items.append(entry as Dictionary)
	return catalog
