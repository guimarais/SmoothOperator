## Design

The web audio context is created while the title theme starts, but browsers can suspend it until a user gesture. Godot resumes it on a click or key press. On first opening the browser main menu with music enabled, show an unobtrusive sound-enabling button. Dismiss the prompt on the first mouse, touch or keyboard press without consuming the event; Godot's browser audio integration unlocks the existing title theme. Do not show the prompt again during the session, or when music is disabled. Preserve all menu navigation and native behavior.
