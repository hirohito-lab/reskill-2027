# reskill-2027

2027年3月1日の仕事復帰に向けた学習リポジトリ。
期間は2026/12/22〜2027/2/28の10週間。平日を中心に1日約4時間（午後）。

## 目的
- 小さなWebアプリを1本、要件定義から承認つき本番リリース・説明資料まで通しで作る
- 復習項目（要件定義〜運用保守、Git・GitHub、JavaScript/TypeScript、React、Web・HTTP・SQL、REST API、Java/Spring Boot、ビルド/デプロイ・CI/CD、AWS構成図、AI活用、説明・資料作成、進捗管理・レビュー）を、すべてこのアプリの工程に紐づけて学ぶ

## 本人の前提
- SE歴約10年（JavaScript・Javaで在庫管理・物流・発注システムを担当）。開発はできるが体系的には学んでいない
- 飛ばすかどうかは経験ではなく確認テストで決める。説明できない所を重点的に学ぶ
- 作業環境：Windows、VS Code、PowerShell、GitHub CLI（gh）

## 計画
- 計画ドキュメント（claude.ai）：https://claude.ai/artifact/4rX3oSUarA5WPebYYC9rAb

| 週 | 期間 | テーマ |
| --- | --- | --- |
| 1 | 12/22〜12/27 | 工程の全体像、要件定義①、Git・GitHub |
| 2 | 12/28〜1/3 | 要件定義②、自作アプリの要件定義書（年末年始・軽め） |
| 3 | 1/4〜1/10 | JavaScript基礎、TypeScript① |
| 4 | 1/11〜1/17 | TypeScript②、React |
| 5 | 1/18〜1/24 | Web・HTTP・SQL基礎、REST API設計、Java |
| 6 | 1/25〜1/31 | Spring BootでAPI実装、画面と結合、PR運用 |
| 7 | 2/1〜2/7 | ビルド、Docker、CI（GitHub Actions） |
| 8 | 2/8〜2/14 | AWS、構成図、CD・承認つき本番リリース |
| 9 | 2/15〜2/21 | 進捗管理、レビュー、会議 |
| 10 | 2/22〜2/28 | 説明、資料作成、総復習 |

基準とするバージョン：React 19系、Java 21／25（LTS）、Spring Boot 4.0、Vite。教材が古い場合は公式ドキュメントで差分を補う。

## リポジトリ構成
- `README.md`：リポジトリの概要
- `CLAUDE.md`：AIへの指示（本ファイル）
- `docs/`：要件定義書、設計書、API仕様書（OpenAPI）、構成図、テンプレート
- `logs/`：学習ログ（`YYYY-MM-DD.md`）
- `scripts/`：`register-issues.ps1`（Issue一括登録）、`issues.csv`（Issue一覧）
- `.github/`：Issueテンプレート（`ISSUE_TEMPLATE/`）、PRテンプレート（`pull_request_template.md`）
- `app/`：自作アプリ（第4週から）

## GitHubの管理
- Organization：`hirohito-lab`
- リポジトリ：`hirohito-lab/reskill-2027`
- Project：#1「復帰準備 2026-12〜2027-02」
  - 項目：Status（Todo／In Progress／Done）、Iteration（week 1〜10、1週間単位、12/22開始）、Estimate(h)、Actual(h)
  - ビュー：All（表）、This week（ボード、今のIteration）、Roadmap
- ラベル：要件定義、フロント、バックエンド、インフラ、Git・GitHub、伝える
- Issueは週ごとのテーマ単位（タイトルは `[W番号] 内容`）。各Issueに完了条件がある

## 1日の進め方
1. 前日のログを見て、今日のゴールを1行で決める。対象のIssueを In Progress にする
2. 最初にAIの確認問題（10問程度）を解き、説明できなかった所を重点に講座・本で学ぶ
3. 実装・ドキュメント作成
4. 今日学んだことを1分で説明して録音する
5. `logs/YYYY-MM-DD.md` に学習ログを書き、Actual(h) を入力。完了したら Done にする

日曜は休み。週次振り返り（Issueテンプレート「週次振り返り」）とAIアップデート確認を30分だけ行う。

## 学習ログの形式
```markdown
# YYYY-MM-DD
- 対象Issue：#番号
- 今日のゴール：
- 確認問題で説明できなかったこと：
- 学んだこと：
- 作ったもの・コミット：
- 時間：見積 h ／ 実績 h
- 明日やること：
```

## PRとリリースの運用
- 第6週から main にブランチ保護を設定し、すべての変更を「ブランチ → PR → CI → セルフレビュー → マージ」で取り込む
- PRの説明に `Closes #番号` を書いてIssueと紐づける
- 自分のPRは承認できないため、承認数は0にし、AIレビューとPRテンプレートのチェックリストでセルフレビューする
- 第8週から、main マージで検証環境へ自動デプロイし、GitHub Environments の承認後に本番へデプロイする。AWSへはOIDCで接続する。リリースごとにタグとリリースノートを作る

## AIへのお願い
- 日本語で答える。コマンドは Windows PowerShell 向けに書く
- 学習中は答えをすぐ出さず、まず確認問題やヒントで理解を確かめる。頼まれたら答えを出す
- 説明は最新バージョン（上記）を基準にし、古い情報や不確かな情報はそう明記する
- 生成したコードや手順は、なぜそうするかも短く説明する
- リポジトリはpublicのため、次のものをファイル・コミット・PRに含めない：パスワード・アクセスキー・トークン・秘密鍵、氏名・メールアドレス・電話番号などの個人情報、所属・住所など本人を特定できる情報
- 削除や本番リリースなど元に戻せない操作は、実行前に確認する
