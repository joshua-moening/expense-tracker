param([int]$Port = 8080)

$root = $PSScriptRoot
$listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, $Port)
$listener.Start()

Write-Host "Expense Tracker running at http://localhost:$Port/"
Write-Host "Press Ctrl+C to stop."

$mime = @{
  ".html" = "text/html; charset=utf-8"
  ".js" = "application/javascript; charset=utf-8"
  ".css" = "text/css; charset=utf-8"
  ".json" = "application/json; charset=utf-8"
  ".webmanifest" = "application/manifest+json; charset=utf-8"
  ".png" = "image/png"
  ".ico" = "image/x-icon"
  ".svg" = "image/svg+xml"
}

while ($true) {
  $client = $listener.AcceptTcpClient()
  try {
    $stream = $client.GetStream()
    $reader = [System.IO.StreamReader]::new($stream)
    $requestLine = $reader.ReadLine()
    if ($null -eq $requestLine) { continue }

    $parts = $requestLine.Split(" ")
    $method = $parts[0]
    $target = $parts[1]
    while (-not [string]::IsNullOrEmpty($reader.ReadLine())) { }

    if ($method -eq "GET") {
      $path = ($target -split "\?")[0]
      if ($path -eq "/") { $path = "/index.html" }
      $path = [System.Uri]::UnescapeDataString($path)
      $file = [System.IO.Path]::GetFullPath((Join-Path $root ($path.TrimStart("/"))))

      $status = "404 Not Found"
      $bytes = $null
      if ($file.StartsWith($root) -and (Test-Path -LiteralPath $file -PathType Leaf)) {
        $status = "200 OK"
        $bytes = [System.IO.File]::ReadAllBytes($file)
      }
      if ($null -eq $bytes) {
        $body = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
        $ext = ""
        $status = "404 Not Found"
        $headers = "HTTP/1.1 $status`r`nContent-Type: text/plain; charset=utf-8`r`nContent-Length: $($body.Length)`r`nConnection: close`r`n`r`n"
        $stream.Write([System.Text.Encoding]::ASCII.GetBytes($headers), 0, $headers.Length)
        $stream.Write($body, 0, $body.Length)
      } else {
        $ext = [System.IO.Path]::GetExtension($file).ToLower()
        $ct = $mime[$ext]
        if (-not $ct) { $ct = "application/octet-stream" }
        $headers = "HTTP/1.1 $status`r`nContent-Type: $ct`r`nContent-Length: $($bytes.Length)`r`nConnection: close`r`nCache-Control: no-cache`r`n`r`n"
        $stream.Write([System.Text.Encoding]::ASCII.GetBytes($headers), 0, $headers.Length)
        $stream.Write($bytes, 0, $bytes.Length)
      }
    } else {
      $msg = [System.Text.Encoding]::UTF8.GetBytes("405 Method Not Allowed")
      $headers = "HTTP/1.1 405 Method Not Allowed`r`nContent-Length: $($msg.Length)`r`nConnection: close`r`n`r`n"
      $stream.Write([System.Text.Encoding]::ASCII.GetBytes($headers), 0, $headers.Length)
      $stream.Write($msg, 0, $msg.Length)
    }
  } finally {
    $client.Close()
  }
}
