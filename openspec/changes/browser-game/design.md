## Design

Export the existing GDScript project with Godot 4.5.1's single-threaded Web template and GL Compatibility renderer. Publish the generated files as a GitHub Pages Actions artifact on main pushes, with `prototype.html` alongside them. The generated index is the site entry point. PRs and manual runs build the same artifact without deploying; deployment is independent of native release signing. Configure GitHub Pages to use GitHub Actions as its source.

Use Godot's browser-backed `user://` storage for saves. Browsers can deny or clear that storage. Confirm startup, controls, audio and save/reload behavior in a real browser, including the project subpath. The single-threaded template avoids requiring cross-origin isolation headers. Browser and mobile performance remain subject to device testing.
