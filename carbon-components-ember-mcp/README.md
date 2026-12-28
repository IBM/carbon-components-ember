# carbon-components-ember-mcp

Gives your AI coding agent the docs for [carbon-components-ember](https://github.com/IBM/carbon-components-ember), in the version your app has installed. For each component, the agent can read its description, how to import it, its arguments and blocks, and example usage from its stories.

It can also search Carbon's icons and design tokens, so it doesn't have to guess a name.

It's an [MCP](https://modelcontextprotocol.io/) server that talks over stdio. Its docs tools are those of the MCP endpoint of carbon-components-ember's Storybook.

## Set up

Install it in your app, next to carbon-components-ember, so it only changes when you update it:

```sh
pnpm add -D carbon-components-ember-mcp
```

Then add it to your agent from your app's directory. The server has to start there, to find the version you have installed. If a workspace installs the server in the root's `node_modules`, use the path to that one.

**Claude Code**, in a terminal:

```sh
claude mcp add carbon-components-ember -- node node_modules/carbon-components-ember-mcp/bin.mjs
```

**VS Code** (GitHub Copilot), in `.vscode/mcp.json`:

```json
{
  "servers": {
    "carbon-components-ember": {
      "type": "stdio",
      "command": "node",
      "args": ["node_modules/carbon-components-ember-mcp/bin.mjs"]
    }
  }
}
```

**Cursor**, in `.cursor/mcp.json`:

```json
{
  "mcpServers": {
    "carbon-components-ember": {
      "command": "node",
      "args": ["node_modules/carbon-components-ember-mcp/bin.mjs"]
    }
  }
}
```

Other agents take the same command: `node node_modules/carbon-components-ember-mcp/bin.mjs`.

## Tools

| Tool              | What it returns                                                                                                               |
| ----------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| `docs-list`       | Every component, with its ID and a summary                                                                                    |
| `docs-show`       | One component: its description, import, guidance, API and story examples                                                      |
| `docs-show-story` | One story's example code                                                                                                      |
| `icons-search`    | The icons that match a word such as "trash" or "warning", each with its import                                                |
| `tokens-search`   | The CSS custom properties and type classes for a use such as "error text", or in place of a value such as `16px` or `#0f62fe` |

## Instructions for your agent

When an agent connects, the server sends it the [agent skill](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/skills/carbon-components-ember/SKILL.md) that ships with the installed carbon-components-ember: to look each component up before using it and type-check the result with Glint, how templates and icons work, and how Carbon React's props map onto arguments. Agents that support MCP server instructions, such as Claude Code, add them to their context. A release without the skill gets a short summary instead.

The skill works without the server too: carbon-components-ember's [README](https://github.com/IBM/carbon-components-ember#use-with-ai-agents) says how to install it.

## Which docs it serves

The server starts in your agent's working directory. It looks for `node_modules/carbon-components-ember` there and in each parent directory, and serves the docs published with that release: `https://ibm.github.io/carbon-components-ember/versions/v<version>-carbon-components-ember/`.

If that release has no published docs, or carbon-components-ember isn't installed, the server falls back to the docs for the `main` branch and says so on stderr.

| Option                   | Use                                                                                              |
| ------------------------ | ------------------------------------------------------------------------------------------------ |
| `--release <version>`    | Serve this release's docs, whatever is installed                                                 |
| `--manifests <url\|dir>` | Read the docs from a running Storybook (e.g. `http://localhost:6006`) or a built one's directory |
