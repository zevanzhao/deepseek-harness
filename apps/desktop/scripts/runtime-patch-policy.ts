/** Desktop-specific selection of workspace and runtime-only dependency patches. */

/** A patch shared with the workspace, excluded from runtime installation, or supplied only to Desktop. */
export type DesktopRuntimePatch =
  | { scope: 'shared'; reason: string }
  | { scope: 'workspace-only'; reason: string }
  | { scope: 'runtime-only'; path: string; reason: string }

/** Every workspace patch requires an explicit Desktop decision; runtime-only entries may add or replace a patch. */
export const DESKTOP_RUNTIME_PATCHES: Readonly<Record<string, DesktopRuntimePatch>> = {
  // loong64-adaption[P24]: electron-builder 的 Arch 枚举补丁只在构建主机生效, 不进入 runtime
  'builder-util@26.16.0': { scope: 'workspace-only', reason: 'LoongArch64 architecture resolution executes on the build host.' },
  // loong64-adaption[P28]: 该补丁让内部模块改走 --expose-internals, 运行时同样需要
  'node-addon-native-custom-loader@0.1.10': { scope: 'shared', reason: 'LoongArch64 hosts read Node internals through --expose-internals instead of the native addon.' },
  '@botiverse/oar@0.67.0': { scope: 'workspace-only', reason: 'Patched OAR adapters are embedded in the provider bundle.' },
  '@earendil-works/pi-ai@1.9.0': { scope: 'shared', reason: 'Runtime providers need Gemini tool-call signatures replayed over Chat Completions.' },
  '@electron/osx-sign@1.3.3': { scope: 'workspace-only', reason: 'Signing executes on the build host.' },
  '@fortune-sheet/core@1.0.4': { scope: 'workspace-only', reason: 'Patched spreadsheet code is embedded in the client bundle.' },
  '@fortune-sheet/react@1.0.4': { scope: 'workspace-only', reason: 'Patched spreadsheet code is embedded in the client bundle.' },
  '@yao-pkg/pkg@6.21.0': { scope: 'workspace-only', reason: 'The executable packer executes on the build host.' },
  'app-builder-lib@26.17.0': { scope: 'workspace-only', reason: 'DMG format validation executes on the build host.' },
  'exceljs@4.4.0': { scope: 'workspace-only', reason: 'The patched parser is embedded in the client bundle and worker.' },
  'lexical@0.49.0': { scope: 'workspace-only', reason: 'The patched editor is embedded in the client bundle.' },
  'mdast-util-gfm-autolink-literal@2.0.1': { scope: 'workspace-only', reason: 'The patched Markdown parser is embedded in the client bundle.' },
  'micromark-extension-gfm-autolink-literal@2.1.0': { scope: 'workspace-only', reason: 'The patched Markdown parser is embedded in the client bundle.' },
  'node-pty@1.2.0-beta.15': { scope: 'workspace-only', reason: 'Runtime terminals need helper resolution and Windows worker cleanup.' },
  // loong64 CLI/Web port: sharp needs loong64 binding selection in the Desktop runtime too.
  'sharp@0.35.5': { scope: 'shared', reason: 'LoongArch64 sharp loads @img/sharp-linux-loong64 at runtime.' },
}

/** Reviewed Desktop dependency constraints, independent of patch selection. */
export const DESKTOP_RUNTIME_DEPENDENCY_OVERRIDES: Readonly<Record<string, string>> = {
  // The provider declares ^1.9.0; its patch is qualified against 1.9.0.
  '@earendil-works/pi-ai@^1.9.0': '1.9.0',
}
