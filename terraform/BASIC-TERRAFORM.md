# Terraform入門

## テーマ：デフォルトVPCにEC2を起動する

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

## tfstateファイル

- terraformでリソースをAWS上に展開すると，同時にローカルにtfstateというログファイルが生成される
    - tfstateファイルには，terraformを使って構築したクラウドの状態情報が記録される

- EC2を起動したときのtfstateを確認する手順
    1. EC2を起動
        - 先ほどのmain.tfから`terraform apply`でAWS上にリソースを展開すると，ローカルのmain.tfと同じ階層にtfstateファイルが自動作成される
    2. tfstateでEC2のIDを確認
        - tfstateファイル内に，インスタンスのIDが記載されている
    3. マネジメントコンソール上でEC2のIDを確認

## EC2の変更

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

## EC2の削除
- 手順
    1. EC2を削除
        - `terraform destroy`を実行
            - 作成したインフラ環境を全て削除する
    2. tfstateを確認


## terraformの基本コマンド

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


# Terraform基本構文

## HCL2とは

- Terraformのソースコードは`HCL2`と呼ばれる独自構文
    - HCL2はHashiCorp Language2の略称
- JSONとの違い
    - HCL2は，簡単なプログラムが組める
    - コメントが書ける
    - ":"ではなく"="で指定
    - ヒアドキュメント（`<<EOF ~~~ EOF`）が利用可能
    - ブロックという表現を用いてリソースや設定を記述する
        - resource：ブロックタイプ
        - resource以降〜"{"の開始前まで：ラベル
- 学習するブロックタイプ
    - locals：外部から変更できないローカル変数
    - variables：外から変更可能な変数
    - terraform：Terraformの設定
    - provider：プロバイダ
    - data：Terraform管理していないリソースの取り込み
    - resource：Terraform管理対象となるリソース
    - output：外部から参照できるようにする値

## 変数

- HCL2で利用可能な変数の種類
    - locals
        - ローカル変数
        - プライベートな変数で外部から変更はできない
    - variables
        - 外部から変更可能な変数
        - コマンドライン実行時にオプションやファイル指定で上書きできる
- localsの定義と参照
    - `locals`ブロックで定義して`${local.<NAME>}`で参照
    ```
    locals {
        project = "tastylog"
        env     = "dev"
    }

    resource <RESOURCE_TYPE> <RESOURCE_NAME> {
        ...
        tags = {
            Name    = "${local.project}-${local.env}-VPC"
        }
        ...
    }

    output <OUTPUT_NAME> {
        ...
    }
    ```
- variablesの定義と参照
    - `variables`ブロックで定義して`${var.<NAME>}`で参照
    ```
    variable "project" {
        type    = string
        default = "tastylog"
    }

    resource <RESOURCE_TYPE> <RESOURCE_NAME> {
        ...
        tags = {
            Name    = "${var.project}-dev-VPC"
        }
        ...
    }

    output <OUTPUT_NAME> {
        ...
    }
    ```

## データ型

- HCL2で扱えるデータ型
    - プリミティブ
        - `string`: Unicode文字列
        - `number`: 数値．整数と小数の両方を表現
        - `bool`: true/falseの2値
    - 構造体
        - `object({<NAME>=<TYPE>, ...})`: キー/バリュー型データ
            - キーごとに型定義できる
        - `tuple([<TYPE>, ...])`: 配列のN番目にどういう型を使うか決められたデータ型
            - RDBでいう1レコードのイメージ
            - 基本は配列表現され，N番目の型が固定される
    - コレクション
        - `list(<TYPE>)`: 特定の型で構成される配列
        - `map(<TYPE>)`: キーが文字列で，バリューが指定された型となる配列
        - `set(<TYPE>)`: 値の重複がない配列

## 外部から変数を与える

- 変数の上書き方法
    1. 環境変数
        - 環境変数へあらかじめ設定してある値を利用する
        ```
        TF_VAR_<NAME>
        ```
    2. 変数ファイル
        - あらかじめ決められた変数ファイル名のファイルに指定する
        ```
        terraform.tfvars
        ```
    3. コマンド引数
        - 以下のコマンド引数で指定された値を利用する
        ```
        -var <NAME>=<VALUE>
        ```
        ```
        -var-file <FILE_PATH>
        ```
    - 同時に同じ変数に対して1~3全て設定をした場合，環境変数>変数ファイル>コマンド引数の順に読み込まれる（つまり，コマンド引数で指定した値が最優先される）
        - また，コマンド引数では，`後勝ち`（コマンド上の後側が一番最後に上書きされる）

- 環境変数を使った上書き
    - ソースコード（main.tf）
        ```
        variable "message" {
            type    = string
            default = "nothing"
        }
        ```
    - 環境変数定義，ビルド実行
        ```
        export TF_VAR_message = "Hello World !"
        terraform apply
        ```
        - TF_VARという固定の接頭辞に変数名を指定する

- 自動読み込みファイルを使った上書き
    - ソースコード（main.tf）
        ```
        variable "message" {
            type    = string
            default = "n
        }
        ```
    - 変数ファイル（terraform.tfvars）
        - 変数ファイルの拡張子は".tfvars"
    - ビルド実行
        ```
        terraform.tfvars
        ```
        - terraform.tfvarsの場合は，引数不要

- コマンド引数を使った上書き
    - ソースコード（main.tf）
        ```
        variable "message" {
            type    = string
            default = "nothing
        }
        ```
    - 変数を指定したコマンド実行
        ```
        terraform apply -var message="Hello World !"
        ```

- 変数の上書き使い分け
    - 環境変数
        - 実行ログに残らない（tfstateには場合により出力される）
        - 鍵情報（ファイルとして残したくないもの），環境依存情報（dev, stgなど，運用管理サーバーで作業するような厳格な場合）
    - 変数ファイル（基本の定義は，変数ファイルを使った外出しがおすすめ
        - git管理できる=構成管理として残せる
        - ロジック（プロビジョン手続き）とデータ変数は切り離せると，git管理したときに変更箇所がわりやすくなる
    - コマンド引数（変数）
        - 実行ログに残る
        - テストで部分的に変換したい，デバッグで一部変更したいなど一時的な利用

## Terraform設定

- terraformブロック
    ```
    terraform {
        ...
    }
    ```
    - Terraform全体に関わる基本的な設定が行われる

- terraformとprovider
    - Terraform本体：terraformとしての基本機能
    - プロバイダー(AWS, Azure, GCPなど)：各クラウドサービスに対応した機能
    - 上記のようにモジュールを分けていることで，さまざまなクラウドで使うことができるようになっている
    - 問題
        - Terraformとプロバイダーでバージョン管理が難しい

- terraform, providerのバージョン固定
    - Terraformのバージョン指定：`required_version`
    - プロバイダーのバージョン指定：`required_providers`

## プロバイダ

- providerブロック
    ```
    provider <PROVIDER_TYPE> {
        ...
    }
    ```
    - プロバイダーの設定が行われる（以下の2つ）

- AWSプロバイダー設定

    - クレデンシャル情報
        - profle：AWSへアクセスするためのプロファイル

    - デフォルトリージョン
        - region：デフォルトリージョン

## データリソース

- dataブロック
    ```
    data <DATA_TYPE> <DATA_NAME> {
        ...
    }
    ```
    - 管理対象外のリソースを取り込める
        - AWS Cloud内に，管理対象のリソースと管理対象外だが利用したいリソースがある
        - 管理対象外だが利用したいリソースには以下などがある
            - AWSが作成したリソース（AWS標準のリソース）
            - 既存システムのリソース
            - 外だしの設定
        - AWS Cloud内で，上記の管理対象外のリソースを`dataブロック`として管理対象のリソースに参照させるという使い方
    - 取り込みたいリソースによって記載方法が異なる
        - 必要に応じて具体的な書き方を学習するのでOK

## 出力

- outputブロック
    ```
    output "<OUTPUT_NAME>" {
        ...
    }
    ```
    - 作成したリソースを外部参照できるようにする
        - dataブロックで読み込む対象は，outputブロックで外部参照できるようにしたものという関係性
    - 使い方
        ```
        resource "aws_instance" "hello-world" {
            ami             = "ami-0ce107ae7af2e92b5"
            instance_type   = "t2.micro"
        }

        output "ec2_instance_id" {
            value = aws_instance.hello-world.id
        }
        ```
        - 外部参照時に指定する名前：ec2_instance_idのラベル
        - キー`value`に対する値として，resourceのラベルをドット繋ぎで指定する

## リソース参照

- リソース間の依存関係がある例
    - サブネットがVPCを参照する場合
        ```
        resource "aws_vpc" "vpc" {
            cidr_block              = "192.168.0.0/20"
            instance_tenancy        = "default"
            enable_dns_support      = true
            enable_dns_hostnames    = true
        }

        resource "aws_subnet" "public_subnet_1a" {
            vpc_id                  = aws_vpc.vpc.id
            availability_zone       = "ap-northeast-1a"
            cidr_block              = "192.168.1.0/24"
            map_public_ip_on_launch = true
        }
        ```
- HCL2でリソース参照する記述
    - "."(ドット)で連結して参照
        ```
        <BLOCK_TYPE>.<LABEL_1>.<LABEL-2>
        ```
        - "."(ドット)連結で表現されるリソースパスを"アドレス"と呼ぶ
        - "<BLOCK_TYPE>." の部分は，resourceブロックの場合省略される
        - 最後の`id`は，リソース情報のうちどの情報かを特定
            - 各リソースでどのような情報が引き出せるかは，公式ドキュメントで確認

## 組み込み関数

- 組み込み関数
    - numeric           ：数値演算．絶対値，切り上げ，切り捨て，最大，最小など．
    - string            ：文字列操作．フォーマット，結合，抜き出しなど．
    - collection        ：配列操作．結合，分割，ソートなど．
    - encoding          ：エンコード．Base64，CSV, JSON, YAMLなどの変換．
    - filesysytem       ：ファイル操作．ディレクトリ名取得，ファイル読み取りなど．
    - data & time       ：日付操作．現在時刻取得，データのフォーマット指定など．
    - Hash & Crypt      ：ハッシュおよび暗号化．Bcrypt, MD5, SHA-256など．
    - IP Network        ：CIDR表記の演算．ホスト名取得，サブネット名取得など．
    - Type Conversion   ：型変換．bool, string, numberなどへの変換．

- 組み込み関数のリファレンス
    - "Docs" -> "Terraform Language" -> "Functions"以下にリファレンスがある
        - 分類ごとに利用可能な関数が参照できる

- 組み込み関数の試し方
    - 指定された設定で関数を実行する
        ```
        terraform console
            [-var <KEY>=<VALUE>]
            [-var-file <VAR_FILE>]
        ```
        - 引数
            - `-var <KEY>=<VALUE>`  ：変数の指定
            - `-var-file <VAR_FILE>`：変数ファイルの指定
        - 注意点
            - 変数を利用したい場合，変数定義された.tfファイルがあるディレクトリで実行する

## ファイル分割

- ファイル分割はTerraformの中でも重要な考え方の1つ

- `terraform apply`の実行
    - 条件
        - カレントディレクトリ内に.tfファイルがあること
    - 仕様
        - カレントディレクトリ内の.tfファイル全てを読み込む
            - 自動的にカレントディレクトリ内の.tfファイルを読み込むため，ファイル名を指定する必要はない
        - サブディレクトリの.tfファイルは読み込まない

- 最小分割構成
    - 最低限は2ファイル準備
        - terraform.tfvars  ：変数を定義
        - main.tf           ：各種リソースを定義
    - mnai.tfの中身が大きくなると分割していく

## 公式ドキュメントの見方

- おさえておきたいドキュメント
    - HCL2      ：HCL2の仕様(言語)に関わるドキュメント
        - "Docs" -> "Terraform Language"から参照可能
    - CLI       ：Terraformのコマンドに関わるドキュメント
        - "Docs" -> "Terraform CLI"
    - Provid    ：providerに関するドキュメント
        - "Registry" -> "Browser Providers"でプロバイダーを選択，"Documentation"

## 雛形作成

1. これから構築するにあたって基本となる構造を作成
    - main.tf
        ```
        variable <VAR_NAME> { ... }

        terraform { ... }

        provider <PROVIDER_TYPE> { ... }
        ```
    - terraform.tfvars
        ```
        (省略)
        ```
    - .gitignore
        - gitignore.ioを利用
2. 作成したら初期化を実施
    ```
    terraform init
    ```
3. イコールの位置を矯正
    ```
    terraform fmt
    ```
    - 整形したい.tfファイルと同じ階層にcdし，上記コマンドを実行


# ステートファイル

## tfstateをS3に保管

## リソース一覧の確認

## リソース詳細の確認

## リソース名の変更

##


# メタ引数

## メタ引数とは

## リソース依存定義

## 複数リソース生成

## ライフサイクル


# リソース依存関係

## リソース依存関係の可視化

## VSCodeプラグインインストール

## リソース依存関係の可視化


# ループと分岐

## for文

## 3項演算子


# モジュール

## モジュールとは

## モジュールの定義と利用