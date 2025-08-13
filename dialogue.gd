extends Node

var story := {
	"scene1": {
		"background_image": "House.png",
		"music": "morning_theme.ogg",
		"content": [
			"Gabriela||Oh no! Exam day na pala ngayon!||Gabriela||right_char|left_text",
			"Teacher||Review well. For you to pass, you must answer all the questions from your neighbors.||Teacher||left_char|right_text"
		],
		"transition_to": "scene2"
	},
	
	"scene2": {
		"background_image": "directions.png",
		"music": "morning_theme.ogg",
		"choices": [
			{"text": "SCIENCE", "next_scene": "scene3"},
			{"text": "MATH", "next_scene": "scene4"},
			{"text": "ENGLISH", "next_scene": "scene5"}
		],
		"transition_to": "story1"
	},
	"story1":{
		"music": "morning_theme.ogg",
		"type": "movement",
	},
	"scene3":{
		"background_image": "questionBackground.png",
		"music": "morning_theme.ogg",
		"subject": "science",
		"questions": []
	},
	"scene4":{
		"background_image": "questionBackground.png",
		"music": "morning_theme.ogg",
		"subject": "math",
		"questions": []
	},
	"scene5":{
		"background_image": "questionBackground.png",
		"music": "morning_theme.ogg",
		"subject": "english",
		"questions": []
	}
	
}
