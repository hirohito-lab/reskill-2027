# Issue一括登録スクリプト（GitHub CLI 使用）
# 使い方：
#   1) 試し実行（何も登録しない）  .\register-issues.ps1 -DryRun
#   2) 本番実行                      .\register-issues.ps1
#   3) 途中から再開（例：23件目から）  .\register-issues.ps1 -StartFrom 23
param(
    [string]$Org = "hirohito-lab",
    [string]$Repo = "hirohito-lab/reskill-2027",
    [int]$ProjectNumber = 1,
    [string]$IterationField = "Iteration",
    [string]$EstimateField = "Estimate(h)",
    [string]$CsvPath = ".\issues.csv",
    [int]$StartFrom = 1,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

# gh の出力（UTF-8）を文字化けせずに受け取る
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

# 一時的なエラー（502など）のときに最大3回まで再試行する
function Invoke-WithRetry([scriptblock]$Action, [string]$What) {
    for ($n = 1; $n -le 3; $n++) {
        $result = & $Action
        if ($LASTEXITCODE -eq 0) { return $result }
        Write-Host "  失敗したため再試行します（$n/3）: $What"
        Start-Sleep -Seconds (5 * $n)
    }
    throw "$What に失敗しました。-StartFrom で再開してください。"
}

# --- 1. Projectの情報（項目ID・Iteration期間）を取得 ---
$query = @'
query($org: String!, $number: Int!) {
  organization(login: $org) {
    projectV2(number: $number) {
      id
      title
      fields(first: 50) {
        nodes {
          ... on ProjectV2FieldCommon { id name }
          ... on ProjectV2IterationField {
            configuration { iterations { id title startDate } }
          }
        }
      }
    }
  }
}
'@

$json = gh api graphql -f query=$query -f org=$Org -F number=$ProjectNumber
if ($LASTEXITCODE -ne 0) { throw "Projectの情報を取得できませんでした。Org名とProject番号を確認してください。" }
$project = ($json | ConvertFrom-Json).data.organization.projectV2
if (-not $project) { throw "Project #$ProjectNumber が $Org に見つかりません。" }

$iterField = $project.fields.nodes | Where-Object { $_.name -eq $IterationField }
$estField  = $project.fields.nodes | Where-Object { $_.name -eq $EstimateField }
if (-not $iterField) { throw "Iteration項目 '$IterationField' が見つかりません（項目名を確認してください）。" }
if (-not $estField)  { throw "見積項目 '$EstimateField' が見つかりません（項目名を確認してください）。" }

$iterations = @($iterField.configuration.iterations | Sort-Object startDate)
Write-Host "Project: $($project.title)"
Write-Host "Iteration: $($iterations.Count) 回分"
$iterations | ForEach-Object { Write-Host "  $($_.title)  開始 $($_.startDate)" }

# --- 2. CSVを読み込み、必要なラベルとIterationの数を確認 ---
$rows = @(Import-Csv -Path $CsvPath -Encoding UTF8)
$maxWeek = ($rows | ForEach-Object { [int]$_.Week } | Measure-Object -Maximum).Maximum
if ($iterations.Count -lt $maxWeek) {
    throw "Iterationが $($iterations.Count) 回分しかありません。Projectの Settings で $maxWeek 回分に増やしてください。"
}

$existingLabels = @(gh label list --repo $Repo --limit 200 --json name --jq '.[].name')
$neededLabels = $rows | Select-Object -ExpandProperty Label -Unique
foreach ($l in $neededLabels) {
    if ($existingLabels -notcontains $l) {
        if ($DryRun) { Write-Host "[DryRun] ラベル作成予定: $l" }
        else {
            gh label create $l --repo $Repo | Out-Null
            if ($LASTEXITCODE -eq 0) { Write-Host "ラベルを作成: $l" }
        }
    }
}

# --- 3. Issueを作成し、Projectに追加して週と見積を設定 ---
$i = 0
foreach ($r in $rows) {
    $i++
    if ($i -lt $StartFrom) { continue }
    $week = [int]$r.Week
    $iter = $iterations[$week - 1]
    $body = "## 完了条件`n- [ ] $($r.Done)`n`n## メモ`n"

    if ($DryRun) {
        Write-Host ("[DryRun] {0,2}/{1} {2} | {3} | {4} | {5}h" -f $i, $rows.Count, $r.Title, $r.Label, $iter.title, $r.Estimate)
        continue
    }

    $out = gh issue create --repo $Repo --title $r.Title --body $body --label $r.Label
    if ($LASTEXITCODE -ne 0) { throw "Issueの作成に失敗: $($r.Title)" }
    $url = ($out | Select-Object -Last 1).Trim()

    $itemId = Invoke-WithRetry { gh project item-add $ProjectNumber --owner $Org --url $url --format json --jq '.id' } "Projectへの追加（$url）"

    Invoke-WithRetry { gh project item-edit --id $itemId --project-id $project.id --field-id $iterField.id --iteration-id $iter.id } "週の設定（$url）" | Out-Null
    Invoke-WithRetry { gh project item-edit --id $itemId --project-id $project.id --field-id $estField.id --number $r.Estimate } "見積の設定（$url）" | Out-Null

    Write-Host ("{0,2}/{1} 登録: {2}  ({3}, {4}h)" -f $i, $rows.Count, $r.Title, $iter.title, $r.Estimate)
}

Write-Host "完了しました。"
