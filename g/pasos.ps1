Clic 1640 120; Clic 1453 825; Clic 340 340; Start-Sleep 3
Clic 1403 222; Start-Sleep 10; Foto 'w11-motor'
Get-Process stockfish -ErrorAction SilentlyContinue | ForEach-Object { "Motor: $($_.ProcessName)" }
Clic 340 288; Clic 1000 905; Start-Sleep 3; Foto 'w12-jugar'
