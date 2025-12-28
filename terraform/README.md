## 概要
本terraformリポジトリは，動画講座で学習したterraformの基礎をまとめたもの．
大きな括りで内容を分け，それぞれでmdファイルを作成する．

### クラウド開発における課題

- 課題：インフラ自体の時代は変わったのにその運用が変わっていない．運用方法を見直して，`素早く品質高くインフラ構築ができるようになる必要がある`

- 解決策：`Infrastructure as Code（IaC）`によって，インフラ構築をコード化することで人のミスを防ぎ品質とスピードをあげる
    ▶︎ インフラをコード化するツールとして「Terraform」を利用し「AWSのインフラ構築全体」をコード化する方法を学ぶ

[Terraformがコード化できる範囲](./images/Infra-to-be-made-by-terraform.png.md)
→ 作成するWebアプリの画面イメージ以外のほぼ全てをterraformで構築可能

### Terraformについて

- Terraformとは
    - コード化された構築設定に従って，自動で任意のクラウド環境に対してデプロイしてくれるツール
    - ポイント
        - 構築設定をコード化できる
        - 操作できる対象システムが複数ある
            - AWS
            - GCP
            - Azure
    - Terraformによる開発の流れ
        1. アカウント作成：クラウド環境を使うための下準備（こればかりは手作業で行う）
        2. Terraformで環境構築
        3. 主導で環境構築：Terraformで対応できないもの

## 学習ページ

### 環境準備
[リンク](./ENV-SETTING.md)

### Terraform入門
[リンク](./BASIC-TERRAFORM.md)

### インフラ構築 ⇄ Terraform
[リンク](./INFRASTRACTURE-BY-TERRAFORM.md)
