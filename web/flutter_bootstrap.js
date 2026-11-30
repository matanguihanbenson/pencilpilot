{{flutter_js}}
{{flutter_build_config}}

// The tool injects the engine bootstrap above. The shell is removed on the
// engine's own first-frame event rather than when runApp() returns, because
// runApp returning does not mean a frame has been painted yet, and removing it
// early leaves an empty page for as long as the first frame takes.
var shellRemoved = false;

function clearBootShell() {
  if (shellRemoved) {
    return;
  }
  shellRemoved = true;
  var shell = document.getElementById('boot-shell');
  if (shell) {
    shell.remove();
  }
}

window.addEventListener('flutter-first-frame', clearBootShell);

_flutter.loader.load({
  onEntrypointLoaded: async function (engineInitializer) {
    var appRunner = await engineInitializer.initializeEngine();
    await appRunner.runApp();
    // Fallback: every current engine dispatches flutter-first-frame, so this
    // should never be what removes the shell. It exists so that an engine build
    // that does not dispatch the event cannot leave the shell covering the app
    // forever. Revisit if the event is ever dropped from the engine contract.
    setTimeout(clearBootShell, 1500);
  },
});
