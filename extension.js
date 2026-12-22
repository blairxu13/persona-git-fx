const path = require("node:path");
const vscode = require("vscode");

function activate(context) {
  const command = vscode.commands.registerCommand("personaGitFx.openTerminal", async () => {
    if (!["win32", "darwin"].includes(process.platform) || vscode.env.remoteName) {
      vscode.window.showInformationMessage("Persona Git FX currently requires a local Windows or macOS window.");
      return;
    }

    const folders = vscode.workspace.workspaceFolders || [];
    let folder = folders[0];
    if (folders.length > 1) {
      folder = await vscode.window.showWorkspaceFolderPick({ placeHolder: "Choose a folder for Persona Git FX" });
      if (!folder) return;
    }

    const isMac = process.platform === "darwin";
    const shell = isMac ? {
      shellPath: "/bin/zsh",
      shellArgs: ["-f", "-i"],
      env: { PERSONA_FX_DIR: context.extensionPath }
    } : {
      shellPath: path.join(process.env.SystemRoot, "System32", "WindowsPowerShell", "v1.0", "powershell.exe"),
      shellArgs: ["-NoLogo", "-NoProfile", "-STA", "-NoExit", "-ExecutionPolicy", "Bypass",
        "-Command", ". $env:PERSONA_GIT_FX_SCRIPT"],
      env: { PERSONA_GIT_FX_SCRIPT: context.asAbsolutePath(".fx/Start.ps1") }
    };
    const terminal = vscode.window.createTerminal({ name: "Persona Git FX", cwd: folder?.uri, ...shell });
    if (isMac) terminal.sendText('source "$PERSONA_FX_DIR/mac/start.zsh"', true);
    terminal.show();
  });
  context.subscriptions.push(command);
}

module.exports = { activate };
