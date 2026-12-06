param(
    [string]$PythonPath = "D:\anaconda3\envs\hlgp_env\python.exe"
)

# 定位当前机器上的 MinGW 编译器，并从目标 Python 环境读取头文件目录 [build]
$CompilerPath = (Get-Command g++.exe -ErrorAction Stop).Source
$PythonPrefix = (& $PythonPath -c "import sys; print(sys.prefix)").Trim()
$NumpyInclude = (& $PythonPath -c "import numpy; print(numpy.get_include())").Trim()
$OutputPath = Join-Path $PSScriptRoot "insertion.pyd"

# 静态链接 MinGW 运行库，避免运行评估时额外依赖编译器目录中的 DLL [link]
& $CompilerPath `
    -std=c++17 `
    -O3 `
    -shared `
    -static-libgcc `
    -static-libstdc++ `
    "-I$PythonPrefix\include" `
    "-I$NumpyInclude" `
    "-L$PythonPrefix\libs" `
    -o $OutputPath `
    (Join-Path $PSScriptRoot "src\insertion.cpp") `
    (Join-Path $PSScriptRoot "src\randomInsertion.cpp") `
    (Join-Path $PSScriptRoot "src\cvrp.cpp") `
    -lpython38

if ($LASTEXITCODE -ne 0) {
    throw "Failed to build insertion.pyd."
}

Write-Output "Built $OutputPath"
