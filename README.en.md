<p align="center"><img src="Artwork/PoruBot-Icon.png" width="88" alt="Chernushka icon"></p>

<h1 align="center">Chernushka</h1>

<p align="center">Formerly PoruBot Agent</p>

<p align="center"><a href="README.md">Русский</a> · <strong>English</strong></p>

<p align="center">Run agents for code, spreadsheets, and files from one window.<br>Choose a folder, describe the task, and run an agent with your own API key.</p>

<p align="center"><a href="https://github.com/porubovsky/PoruBot-Agent/releases/latest"><strong>Download for macOS</strong></a> · <a href="https://github.com/porubovsky/PoruBot-Agent/releases/tag/v2.12.1">Windows x64</a></p>

![Chernushka on macOS, with model settings on the left and a sales analysis on the right](Artwork/screenshots/macos-agent.png)

## Getting started

1. Download a build from the release page. On **macOS 13+ (Intel and Apple Silicon)**, open the DMG and drag Chernushka to Applications. On **Windows 10/11 x64**, extract the ZIP and open `PoruBot Agent.exe`.
2. Choose an engine, enter your API key, and select a working folder. If the CLI is missing, PoruBot downloads and runs the provider's official installer.
3. Describe a task, such as “Look at the sales spreadsheet and find the busiest day.” Choose a model and thinking level or use the defaults.

| Engine | API key |
| --- | --- |
| Antigravity | Gemini API key from Google AI Studio |
| Codex | OpenAI API key |
| Claude Code | Anthropic API key |
| OpenRouter | OpenRouter API key. Runs through Claude Code. |

On macOS, **Remember key** saves your key in Keychain. On Windows, **Save key** uses encrypted storage tied to your Windows profile. The Windows toolbar offers light, dark, and system themes.

Choose **Русский** or **English** in the toolbar. The language changes the next time you launch Chernushka.

On macOS, **Check for updates…** checks GitHub for the latest stable release. If a new version is available, click **Update and relaunch**.

On macOS, choose **ChatGPT** under Connection for Codex. Chernushka uses the current Codex CLI session. If you need to sign in, click **Sign in with ChatGPT…** and complete sign-in in your browser. Codex CLI supplies the models and reasoning levels. Click **Refresh Codex models** to reload the list.

For Antigravity and Claude Code, and for Codex on Windows, select **CLI account** and open **How to sign in…**. OpenRouter requires an API key.

## What you can do

- **Work on a project.** **Freeform** sends your text as written. Choose **Code**, **Data**, or **Question** for task-specific instructions. Select **Template…** to edit and save the instructions for the selected mode. Use **Prompt** to edit the text for a single run. Use the **Plan** CLI mode to ask for an outline before changes begin.
- **Resume a conversation.** For Codex and Antigravity, select a previous conversation for the working folder. On macOS, **Codex conversations…** loads local Codex CLI conversations and lets you search by title, preview, or folder. Use **All folders** to find conversations from other projects. You can also enter a session ID from the CLI.
- **Follow a run.** The status line shows what the CLI is doing and how much time has elapsed. Expand **Activity** to see the sequence of events for the current or most recent task. Responses appear as CLI messages arrive. Click **Copy** to copy the response. **Stop** keeps the output received so far. **Repeat** sends the last request again with the same settings. Changes already made to files remain after you stop a run.
- **Track usage.** Chernushka shows token counts when the CLI reports them. It displays Claude Code's cost estimate and can estimate OpenRouter costs from current catalog rates when exact model IDs and token counts are available.

**History** keeps up to 150 local runs. Search or remove entries, reopen a prompt and response, or continue a supported session. **Codex conversations…** also shows CLI conversations from the selected folder or all projects. **Thinking** displays the text that the CLI makes visible.

## Generate images

Switch to **Image**, choose Google (Nano Banana 2.1) or OpenAI (GPT Image 2.6 Flare), and describe the image you want. Chernushka saves the result to the working folder. On macOS, choose **ChatGPT** under Connection for OpenAI to generate with your Codex account. Images count toward your Codex usage limits. Google and **API key** mode require the selected provider’s API key.

To guide either generator with an image, select **Add reference…**, choose a PNG, JPEG, or WebP file up to 10 MB, and describe what to keep or change. Chernushka sends the reference with your prompt when you run the request. The result is saved as a separate file.

![Image mode on macOS in the light theme, with an example prompt and output](Artwork/screenshots/macos-image.png)

*The screenshots show demo content in the Russian interface.*

<details>
<summary>Agent access</summary>

Start with the project's working folder. Extended access settings persist between launches. Plan mode leaves extended access disabled. Antigravity has separate controls for allowing all commands, accessing other folders, and running commands outside the sandbox within your operating system permissions.

On Windows, Claude Code and OpenRouter can work with files. Choose Antigravity or Codex for tasks that require running shell commands.

</details>

<details>
<summary>Build from source</summary>

On macOS, install the Xcode Command Line Tools and run `bash macOS/build.sh`. The script builds for the current Mac's architecture. Run `bash macOS/tests/run.sh` to check CLI output handling and cancellation without API keys.

For Windows, use the .NET 10 SDK.

```sh
dotnet publish Windows/Desktop/PoruBot.csproj -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true
```

The icon source and packaging script are in `Artwork`.

</details>
