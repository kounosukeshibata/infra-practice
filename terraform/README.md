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

### aws cli について
1. aws cli をインストール
    - https://docs.aws.amazon.com/ja_jp/cli/latest/userguide/getting-started-install.html
2. ターミナルを開いて以下のコマンドで正しくインストールされているかを確認
    ```
    aws --version
    ```

### 必要なIAMユーザーと権限

- AWS CLI管理用（rootユーザー）
    - 必要ポリシー：すべてのリソースに対するFullAccess
- Terraform用
    - 必要ポリシー：すべてのリソースに対するFullAccess
- プロファイル
    - AWS CLIを使ってAWSを操作するときに使う認証情報
    - 上記のユーザーの切り替えを行うための方法

    [aws-profile](./images/aws-profile.png.md)

    - AWS CLIの初期化時に`aws configure`というコマンドを打ち，USER/.aws/credentialsの認証情報が生成される
        - 事前にGUI上でIAMユーザーアカウントを作成し，アクセスキーとシークレットキーを生成する
        - `aws configure`コマンド実行時に，cli上で入力を求められる
    - credentialsには，複数のプロファイルが作成される
        - 1つのプロファイルには，アクセスキーとシークレットアクセスキーのペアが格納される
        - このプロファイルを切り替えることで，アカウントの切り替えに相当させる
        - (注意) access_keyとsecret_keyの黄身合わせが流出すると，該当ユーザーで好きな操作ができる

### Terraformのインストール

- tfenv
    - Terraformのバージョン管理をしてくれるツール
    - インターネット上からTerraformをローカルにダウンロードして使用する．
        - ローカルに今何があるかを確認するコード
            ```
            tfenv list
            ```

1. tfenvインストール
    - GitHubリポジトリクローン
        ```
        cd ~
        git clone http://github.com/tfutils/tfenv.git .tfenv
        ```
    - .zshrc追加（Mac（macOS Catalina以降）の標準ターミナルは、Bash（バッシュ）ではなく Zsh（ゼットシェルの略） になっている）
        ```
        export PATH=$PATH:~/.packer/bin
        ```
2. Terraformインストール
    - tfenvを使ってインストール
        ```
        tfenv list-remote
        tfenv install <VERSION>
        tfenv use <VERSION>
        ```
    - 動作確認
        ```
        terraform version
        ```

### git-secrets

- git-secretsとは
    - 謝ってコミットするのを防いでくれるツール

- インストール手順
    1. git-secretsインストール
        ```
        brew install git-secrets
        ```
    2. git-secrets初期化
        ```
        git secrets --register-aws --global
        git secrets --install ~/.git-templates/git-secrets
        git config --global init.templatedir ~/.git-templates/git-secrets
        ```
    3. 動作確認
        ```
        git init
        git add .
        git commit -m "test"
        ```

## 学習ページ

### 環境準備
[リンク](./ENV-SETTING.md)

### Terraform入門
[リンク](./BASIC-TERRAFORM.md)

### インフラ構築 ⇄ Terraform
[リンク](./INFRASTRACTURE-BY-TERRAFORM.md)
