extends Label

func refresh():
	text = str(multiplayer.get_unique_id())
