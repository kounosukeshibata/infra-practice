# Terraform入門

## もくじ
1. [デフォルトVPCにEC2を起動する](#launch-EC2-instance)
1. [tfstateファイル](#tfstate-file)
1. [EC2の変更](#edit-EC2)
1. [EC2の削除](#remove-EC2)
1. [terraformの基本コマンド](#fundamental-command-terraform)

## テーマ：デフォルトVPCにEC2を起動する <a id="launch-EC2-instance"></a>

![概要](./images/terraform-EC2-on-VPC.png)

1. ソースコード作成
[main.tf](./Infrastructure/main.tf)

2. Terraformコマンド実行
- 初期化処理
    - 一番最初にterraformコマンドを実行する場合は，初期化処理が必要になる
        - 初期化処理が終わったらterraformを利用できるようになる
    ```
    terraform init
    ```
- AWS上にEC2の起動を指示する
    - 以下のコマンドで，main.tfのソースコードを実行する
    ```
    terraform apply
    ```
    - applyコマンドを実行すると，これから加える変更の概要が出てくる
        - 確認の上，特に問題なければyesを打つ

3. 作成されたEC2を確認
- マネジメントコンソール上で確認する

## tfstateファイル <a id="tfstate-file"></a>

- terraformでリソースをAWS上に展開すると，同時にローカルにtfstateというログファイルが生成される
    - tfstateファイルには，terraformを使って構築したクラウドの状態情報が記録される

- EC2を起動したときのtfstateを確認する手順
    1. EC2を起動
        - 先ほどのmain.tfから`terraform apply`でAWS上にリソースを展開すると，ローカルのmain.tfと同じ階層にtfstateファイルが自動作成される
    2. tfstateでEC2のIDを確認
        - tfstateファイル内に，インスタンスのIDが記載されている
    3. マネジメントコンソール上でEC2のIDを確認

## EC2の変更 <a id="edit-EC2"></a>

- 再作成なし
    - 手順
        1. EC2にタグ追加して適用
            - main.tfのリソースにtagsを追加する
            - `terraform apply`を実行
        2. tfstateの確認
            - マネジメントコンソールのインスタンスページでタグの内容を確認
    - 結論
        - このようにソースコードを変更してapplyを行うことで，差分適用が可能（tfstateファイルがあるため）

- 再作成あり
    - 行うこと
        - EC2にNGINXインストール
    - 手順
        1. UserDataにNGINXをインストールするスクリプトを追加
            - `user_data`：起動時に処理されるスクリプト
                - 既に起動中のものには変更を加えることはできないので，つまり再作成されることになる
            - `terraform apply`で適用する
                - replacedが表示され，複数の置き換えが発生する
        2. tfstateの確認

## EC2の削除 <a id="remove-EC2"></a>
- 手順
    1. EC2を削除
        - `terraform destroy`を実行
            - 作成したインフラ環境を全て削除する
    2. tfstateを確認


## terraformの基本コマンド <a id="fundamental-command-terraform"></a>

- `terraform plan`
    - 意味
        - 現状のソースコードを元に実行計画を確認
            - 実行計画：どのような変更を加えるかという一覧
    - 構文
        ```
        terraform plan
            [-var <KEY>=<VALUE>]
            [-var-file <VAR_FILE>]
        ```
        - 引数
            - `-var <KEY>=<VALUE>`：変数の指定
            - `-var-file <FILE>`：変数ファイルの指定

- `terraform apply`
    - 意味
        - ソースコードに従って変更を適用する
    - 構文
        ```
        terraform apply
            [-auto-approve]
            [-var <KEY>=<VALUE>]
            [-var-file <VAR_FILE>]
        ```
        - 引数
            - `-auto-approve`：実行計画の確認なしで適用
            - `-var <KEY>=<VALUE>`：変数の指定
            - `-var-file <FILE>`：変数ファイルの指定

- `terraform destroy`
    - 意味
        - Terraform管理のインフラ環境を削除する
    - 構文
        ```
        terraform destroy
            [-auto-approve]
        ```
        - 引数
            - `-auto-approve`：実行計画の確認なしで適用
    - メモ
        - 手作業で削除すると削除し忘れが心配だが，このコマンドを実行すればインフラ環境を全て削除できるので便利
