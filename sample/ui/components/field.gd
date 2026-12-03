class_name Field
extends VBoxContainer

func setup(text: String, control: Control) -> Field:
	($Label as Label).text = text
	add_child(control)
	return self
