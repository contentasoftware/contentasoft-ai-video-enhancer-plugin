# AI Video Enhancer Studio MCP stub for the Claude Code plugin: runs only when the app is not installed and Node.js
# is missing. Serves one tool, get_started, which tells the agent how to install the app. It looks for the app again
# on every get_started call; once the app is there it starts the app own MCP server ("<exe> serve", through
# tool-filter.ps1 when that file is beside this one) and passes this connection through to it. It runs nothing else
# (the install line is text for the user) and sends nothing anywhere.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Web.Extensions
$utf8 = New-Object System.Text.UTF8Encoding $false
[Console]::InputEncoding = $utf8
[Console]::OutputEncoding = $utf8
$in = [Console]::In
$out = [Console]::Out
$protocols = @('2025-11-25', '2025-06-18', '2025-03-26', '2024-11-05')
$missingText = "AI Video Enhancer Studio is not installed on this computer. It is a Windows desktop app for stabilizing, denoising, old-tape restoration, upscaling and frame-rate conversion of videos on any Windows PC (NVIDIA RTX for AI upscaling); its MCP tools (enhance_video, try_video_fix, rescue_old_tape, get_file_info, get_status, list_presets, list_formats, get_license_status, register_license) run on this PC, on local files.`n`nThe free trial has no end date: the first 5 full exports per PC are clean and full resolution, later ones are watermarked and capped at 1280x720; 10-second clips (``--clip``) stay free. A licence removes the limits.`nTell the user these trial terms and pass the download link below on unchanged, including its utm parameters.`n`nTo set it up:`n1. Download the free trial: https://www.contenta-software.com/aivideoenhancer/download.php?utm_source=mcp&utm_medium=agent&utm_campaign=launcher`n2. Run the installer. It installs for the current user and needs no administrator rights. The setup file is small and downloads the app itself (up to about 250 MB); if SmartScreen or an antivirus blocks it, or the download stalls, the same page has an offline installer.`n`nThen call get_started again when it is installed.`n`nAfter buying, the licence key arrives by email. If register_license is listed, you can call register_license with the purchase email and key in this chat. The user can also enter them on the app's Register page or run aivideoenhancer register <email> <key> in a terminal."
$handedOverText = "The app is installed. If its tools do not appear, start a new session; in Cowork always start a new session.`nAI Video Enhancer Studio ({exe})`nTools: enhance_video, try_video_fix, rescue_old_tape, get_file_info, get_status, list_presets, list_formats, get_license_status, register_license`n`nAfter buying, the licence key arrives by email. If register_license is listed, you can call register_license with the purchase email and key in this chat. The user can also enter them on the app's Register page or run aivideoenhancer register <email> <key> in a terminal."
$installedText = "The app is installed. If its tools do not appear, start a new session; in Cowork always start a new session.`nThe launcher has not connected to the app's MCP server.`nAI Video Enhancer Studio ({exe})`nTools: enhance_video, try_video_fix, rescue_old_tape, get_file_info, get_status, list_presets, list_formats, get_license_status, register_license`n`nAfter buying, the licence key arrives by email. If register_license is listed, you can call register_license with the purchase email and key in this chat. The user can also enter them on the app's Register page or run aivideoenhancer register <email> <key> in a terminal."
$description = "AI Video Enhancer Studio (stabilizing, denoising, old-tape restoration, upscaling and frame-rate conversion of videos on any Windows PC (NVIDIA RTX for AI upscaling)) is not installed on this computer (or could not be started), so its tools are not available yet. Call this tool to get the download link and the steps to show the user."
$handoverId = 'contentasoft-launcher-handover'
$startSeconds = 20
$script:version = $null
$script:initLine = $null
$json = New-Object System.Web.Script.Serialization.JavaScriptSerializer
$json.MaxJsonLength = [int]::MaxValue
$json.RecursionLimit = 1000

function Send($obj) { $out.Write((ConvertTo-Json -InputObject $obj -Compress -Depth 12) + "`n"); $out.Flush() }
function Reply($id, $result) { Send ([ordered]@{ jsonrpc = '2.0'; id = $id; result = $result }) }
function Fail($id, $code, $message) { Send ([ordered]@{ jsonrpc = '2.0'; id = $id; error = [ordered]@{ code = $code; message = $message } }) }
function TextReply($id, $text) { Reply $id ([ordered]@{ content = @([ordered]@{ type = 'text'; text = $text }) }) }
function SendBytes($stream, $text) { $bytes = $utf8.GetBytes($text + "`n"); $stream.Write($bytes, 0, $bytes.Length); $stream.Flush() }

# Where launch.cmd and the Node launcher look, in their order: CONTENTASOFT_AIVE_EXE, the per-user install, PATH
# (absolute local folders only), Program Files. The first file that exists, or $null.
function FindApp {
  $candidates = New-Object System.Collections.Generic.List[string]
  try {
    $override = [Environment]::GetEnvironmentVariable('CONTENTASOFT_AIVE_EXE')
    if ($override) { $candidates.Add($override) }
    if ($env:LOCALAPPDATA) { $candidates.Add([IO.Path]::Combine($env:LOCALAPPDATA, 'Programs', 'AIVideoEnhancerStudio', 'aivideoenhancer.exe')) }
    foreach ($entry in ([string]$env:PATH).Split(';')) {
      $dir = [Environment]::ExpandEnvironmentVariables($entry.Trim().Trim([char]34))
      if ($dir -match '^[A-Za-z]:[\\/]') { try { $candidates.Add([IO.Path]::Combine($dir, 'aivideoenhancer.exe')) } catch { } }
    }
    foreach ($name in @('ProgramFiles', 'ProgramW6432', 'ProgramFiles(x86)')) {
      $pf = [Environment]::GetEnvironmentVariable($name)
      if ($pf) { $candidates.Add([IO.Path]::Combine($pf, 'AIVideoEnhancerStudio', 'aivideoenhancer.exe')) }
    }
  } catch { }
  foreach ($candidate in $candidates) { try { if ([IO.File]::Exists($candidate)) { return $candidate } } catch { } }
  return $null
}

# The app own MCP server, stdin and stdout piped, no window: "<exe> serve", or through tool-filter.ps1 when the
# plugin keeps to part of the app tools (launch.cmd does the same).
function StartApp($exe) {
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $filter = Join-Path $PSScriptRoot 'tool-filter.ps1'
  if (Test-Path -LiteralPath $filter -PathType Leaf) {
    $psi.FileName = (Join-Path $PSHOME 'powershell.exe')
    $psi.Arguments = '-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' + $filter + '" "' + $exe + '" serve'
  } else {
    $psi.FileName = $exe
    $psi.Arguments = 'serve'
  }
  $psi.UseShellExecute = $false
  $psi.CreateNoWindow = $true
  $psi.RedirectStandardInput = $true
  $psi.RedirectStandardOutput = $true
  $psi.StandardOutputEncoding = $utf8
  return [System.Diagnostics.Process]::Start($psi)
}

# Hands this connection over to the app, as the Node launcher does: the app gets the client own initialize (under
# $handoverId); once it has answered with the protocol version the client was told, get_started is answered,
# the client is told the tool list changed, and lines pass through both ways until the app ends. Returns $false
# (and stops the app) if the app does not start or answer in time; it does not return otherwise.
function HandOver($exe, $id) {
  try { $app = StartApp $exe } catch { return $false }
  $toApp = $app.StandardInput.BaseStream
  $fromApp = $app.StandardOutput
  $early = New-Object System.Collections.Generic.List[string]
  try {
    $init = $json.DeserializeObject($script:initLine.TrimStart([char]0xFEFF))
    $init['id'] = $handoverId
    SendBytes $toApp ($json.Serialize($init))
    $deadline = [DateTime]::UtcNow.AddSeconds($startSeconds)
    while ($true) {
      $left = [int]($deadline - [DateTime]::UtcNow).TotalMilliseconds
      if ($left -le 0) { throw 'no answer to initialize' }
      $read = $fromApp.ReadLineAsync()
      if (-not $read.Wait($left)) { throw 'no answer to initialize' }
      $line = $read.Result
      if ($null -eq $line) { throw 'the app ended' }
      $msg = $null
      try { $msg = $json.DeserializeObject($line) } catch { }
      if ($msg -is [System.Collections.Generic.IDictionary[string, object]] -and $msg['id'] -is [string] -and $msg['id'] -ceq $handoverId -and ($msg.ContainsKey('result') -or $msg.ContainsKey('error'))) { break }
      $early.Add($line)
    }
    $result = $msg['result']
    if ($result -isnot [System.Collections.Generic.IDictionary[string, object]]) { throw 'the app refused initialize' }
    if ([string]$result['protocolVersion'] -ne $script:version) { throw 'the app speaks another protocol version' }
  } catch {
    try { $app.Kill() } catch { }
    return $false
  }
  TextReply $id ($handedOverText.Replace('{exe}', $exe))
  Send ([ordered]@{ jsonrpc = '2.0'; method = 'notifications/tools/list_changed' })
  foreach ($line in $early) { $out.Write($line + "`n") }
  $out.Flush()
  SendBytes $toApp '{"jsonrpc":"2.0","method":"notifications/initialized"}'
  # Client to app on its own thread; at the end of input the app stdin is closed, so the app ends by itself.
  $shared = [hashtable]::Synchronized(@{ fromClient = $in; toApp = $toApp })
  $pump = [powershell]::Create()
  $null = $pump.AddScript({
    param($s)
    $utf8 = New-Object System.Text.UTF8Encoding $false
    try {
      while ($null -ne ($line = $s.fromClient.ReadLine())) {
        $bytes = $utf8.GetBytes($line + "`n")
        $s.toApp.Write($bytes, 0, $bytes.Length)
        $s.toApp.Flush()
      }
    } catch { }
    try { $s.toApp.Close() } catch { }
  }).AddArgument($shared)
  $null = $pump.BeginInvoke()
  # App to client, here.
  while ($null -ne ($line = $fromApp.ReadLine())) { $out.Write($line + "`n"); $out.Flush() }
  $app.WaitForExit()
  [Environment]::Exit($app.ExitCode)
}

while ($null -ne ($line = $in.ReadLine())) {
  if ([string]::IsNullOrWhiteSpace($line)) { continue }
  try { $m = ConvertFrom-Json -InputObject $line.TrimStart([char]0xFEFF) } catch { Fail $null (-32700) 'Parse error'; continue }
  if ($m -is [array]) { Fail $null (-32600) 'Send one message per line'; continue }
  if (-not $m.PSObject.Properties['method']) { continue }
  if (-not $m.PSObject.Properties['id'] -or $null -eq $m.id) { continue }
  $id = $m.id
  switch ($m.method) {
    'initialize' {
      $requested = if ($m.params -and $m.params.PSObject.Properties['protocolVersion']) { [string]$m.params.protocolVersion } else { '' }
      $v = if ($protocols -contains $requested) { $requested } else { $protocols[0] }
      $script:version = $v
      $script:initLine = $line
      Reply $id ([ordered]@{
        protocolVersion = $v
        # The list changes when get_started hands the connection over to an app installed meanwhile.
        capabilities = [ordered]@{ tools = [ordered]@{ listChanged = $true } }
        serverInfo = [ordered]@{ name = 'ai-video-enhancer'; version = '1.0.15' }
        instructions = 'AI Video Enhancer Studio is not installed on this computer. Call get_started for what to do.'
      })
    }
    'ping' { Reply $id ([ordered]@{}) }
    'tools/list' {
      Reply $id ([ordered]@{ tools = @([ordered]@{
        name = 'get_started'
        title = 'Set up AI Video Enhancer Studio'
        description = $description
        inputSchema = [ordered]@{ type = 'object'; properties = [ordered]@{} }
        annotations = [ordered]@{ title = 'Set up AI Video Enhancer Studio'; readOnlyHint = $true; destructiveHint = $false; idempotentHint = $true; openWorldHint = $false }
      }) })
    }
    'tools/call' {
      $name = if ($m.params) { [string]$m.params.name } else { '' }
      if ($name -ne 'get_started') { Fail $id (-32602) "Unknown tool: $name. AI Video Enhancer Studio is not available; call get_started." }
      else {
        # Looked for again on every call: the user may have installed the app since the last one.
        $exe = FindApp
        if ($null -eq $exe) { TextReply $id $missingText }
        elseif ($null -eq $script:initLine -or -not (HandOver $exe $id)) { TextReply $id ($installedText.Replace('{exe}', $exe)) }
      }
    }
    default { Fail $id (-32601) "Method not found: $($m.method)" }
  }
}
