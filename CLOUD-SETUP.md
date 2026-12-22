# Work on RestClient.Net from your phone

All three services use [the same setup script](.devcontainer/setup.sh) in a Linux cloud session. It uses the environment’s Node.js, installs missing .NET SDKs, and restores the solution and website dependencies.

## Claude Code

Open [Claude Code](https://claude.ai/code), connect GitHub and start a cloud session on `MelbourneDeveloper/RestClient.Net`. The SessionStart hook runs setup. Then open the Code tab in the Claude phone app to start or resume a session.

## Google Antigravity

In [Antigravity Mobile](https://antigravity.google/docs/mobile/getting-started/), choose **Remote Agents** and connect GitHub using a personal Google Account. Pick `MelbourneDeveloper/RestClient.Net` and the branch. The repository configuration runs setup.

## Codex

Open [Codex](https://chatgpt.com/codex) and choose **Work in → Cloud → Create environment**. Connect GitHub, add `MelbourneDeveloper/RestClient.Net`, set the install script to `bash .devcontainer/setup.sh`, and publish the environment. Select it from Codex in the ChatGPT phone app.

## Verify the checkout

Run `dotnet build RestClient.sln --configuration Release --no-restore /warnaserror` and `npm --prefix Website run build`. The Nuclia integration tests require Docker Compose. The website browser suite runs on the Ubuntu version pinned by the Website workflow.
