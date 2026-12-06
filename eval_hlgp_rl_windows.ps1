param(
    [int]$BatchSize = 1,
    [int]$ProblemSize = 1000,
    [int]$GnnTopK = 100,
    [int]$EvalRevisionIters = 1,
    [int]$ValsetSize = 1,
    [string]$DatasetName = "1000",
    [string]$PythonPath = "D:\anaconda3\envs\hlgp_env\python.exe"
)

# 所有相对路径均以 RL 评估目录为基准，与原始 Shell 脚本保持一致 [path]
$EvalDirectory = Join-Path $PSScriptRoot "graph_partition\hlgp_rl"
Push-Location $EvalDirectory
try {
    & $PythonPath eval.py `
        --log_path ../../results/hlgp_rl `
        --glb_model_load_path ../../pretrained/hlgp_rl `
        --loc_model_load_path ../../pretrained/hlgp_rl `
        --revision_lens 20 `
        --revision_iters 5 `
        --batch_size $BatchSize `
        --valset_size $ValsetSize `
        --problem_size $ProblemSize `
        --gnn_topK $GnnTopK `
        --perm_model_type am_reviser `
        --perm_device 0 `
        --glb_part_device 0 `
        --loc_part_device 0 `
        --eval_revision_iters $EvalRevisionIters `
        --revise_direction forward `
        --use_local_policy `
        --use_subp_eval 1 `
        --dataset_path "../../data/vrp/vrp${DatasetName}_test_seed1234.pkl"

    if ($LASTEXITCODE -ne 0) {
        throw "RL-HLGP evaluation failed."
    }
}
finally {
    Pop-Location
}
