$ErrorActionPreference = "Stop"

$Python = ".\.venv\Scripts\python.exe"
$Streamlit = ".\.venv\Scripts\streamlit.exe"

if (-not (Test-Path $Python)) {
    python -m venv .venv
    & $Python -m pip install -r requirements.txt
}

& $Python -m pip install -r requirements.txt

$Port = $null
foreach ($Candidate in @(11000, 11001, 8501, 8502, 8503, 8080, 8888)) {
    $Available = & $Python -c "import socket, sys; s=socket.socket(); rc=0
try: s.bind(('127.0.0.1', $Candidate))
except OSError: rc=1
finally: s.close()
sys.exit(rc)"
    if ($LASTEXITCODE -eq 0) {
        $Port = $Candidate
        break
    }
}

if ($null -eq $Port) {
    Write-Error "Nenhuma porta disponivel entre 11000, 11001, 8501, 8502, 8503, 8080, 8888. Feche algum processo e tente novamente."
    exit 1
}

Write-Host "Iniciando dashboard na porta $Port..."
& $Streamlit run dashboard_app.py --server.port $Port --server.address 127.0.0.1 --server.headless true --browser.gatherUsageStats false
