## ローカル開発環境の設定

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

### VSCodeプラグイン

- HashiCorp Terraformをインストール