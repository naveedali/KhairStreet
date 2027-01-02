extends TestCase
## Text must never rely on fonts that happen to be installed on the device.


func test_bundled_fonts_have_every_character_on_screen() -> void:
	var fonts: Array[Font] = [
		load("res://assets/fonts/BalooBhaijaan2.ttf"),
		load("res://assets/fonts/NotoNaskhArabic-Honorifics.ttf"),
	]
	var file := FileAccess.open("res://data/strings.csv", FileAccess.READ)
	file.get_csv_line()  # Heading row.
	var missing := {}
	var letters := 0
	while not file.eof_reached():
		var row := file.get_csv_line()
		for text in row.slice(1):
			for letter in text:
				letters += 1
				if not fonts.any(func(font: FontFile) -> bool: return font.has_char(letter.unicode_at(0))):
					missing[letter] = row[0]
	check(letters > 500, "read only %d letters" % letters)
	check(missing.is_empty(), "no bundled font has: %s" % missing)
