param(
    [int]$BatchSize = 1,
    [int]$BeamSize = 1,
    [int]$ProblemSize = 1000,
    [int]$Knns = 250,
    [int]$EvalRevisionIters = 1,
    [int]$ValsetSize = 1,
    [string]$DatasetName = "1000",
    [string]$PythonPath = "D:\anaconda3\envs\hlgp_env\python.exe"
)

# 所有相对路径均以 SL 评估目录为基准，与原始 Shell 脚本保持一致 [path]
$EvalDirectory = Join-Path $PSScriptRoot "graph_partition\hlgp_sl"
Push-Location $EvalDirectory
try {
    & $PythonPath eval.py `
        --log_path ../../results/hlgp_sl `
        --batch_size $BatchSize `
        --beam_size $BeamSize `
        --problem_size $ProblemSize `
        --valset_size $ValsetSize `
        --problem_type cvrp `
        --revision_lens 20 `
        --revision_iters 5 `
        --knns $Knns `
        --perm_decode_type greedy `
        --perm_model_type am_reviser `
        --perm_device 0 `
        --glb_part_device 0 `
        --loc_part_device 0 `
        --model_load_path ../../pretrained/hlgp_sl `
        --revise_direction forward `
        --eval_revision_iters $EvalRevisionIters `
        --use_local_policy `
        --dataset_path "../../data/vrp/vrp${DatasetName}_test_seed1234.pkl"

    if ($LASTEXITCODE -ne 0) {
        throw "SL-HLGP evaluation failed."
    }
}
finally {
    Pop-Location
}
