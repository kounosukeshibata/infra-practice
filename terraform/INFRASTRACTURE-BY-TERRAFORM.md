# 学習内容： BtoC Webサービスのインフラ開発

## もくじ
1. [Terraform基本構文](#basic-sentence-structure-of-terraform)
1. [共同開発-ステートファイルについて](#state-file)
1. [メタ引数](#meta-arguments)
1. [リソースの依存関係](#dependencies-of-resource)
1. [ループと分岐](#loop-and-branch)
1. [モジュール](#modules)

## AWS（Terraformの学習範囲外なので割愛）

いわゆるWebアプリケーションを作る際に必要となる以下のリソースについて学習する．

- VPC
- SG(セキュリティグループ)
- RDS
- EC2
- Parameter Store
- ELB
- Route53
- CloudFront
- ASG(オートスケーリンググループ)
- IAM


## Terraform基本構文 <a id="basic-sentence-structure-of-terraform"></a>

### HCL2とは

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

### 変数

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

### データ型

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

### 外部から変数を与える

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

### Terraform設定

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

### プロバイダ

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

### データリソース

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

### 出力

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

### リソース参照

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

### 組み込み関数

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

### ファイル分割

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

### 公式ドキュメントの見方

- おさえておきたいドキュメント
    - HCL2      ：HCL2の仕様(言語)に関わるドキュメント
        - "Docs" -> "Terraform Language"から参照可能
    - CLI       ：Terraformのコマンドに関わるドキュメント
        - "Docs" -> "Terraform CLI"
    - Provid    ：providerに関するドキュメント
        - "Registry" -> "Browser Providers"でプロバイダーを選択，"Documentation"

### 雛形作成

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


## 共同開発 - ステートファイルについて <a id="state-file"></a>

### tfstateをS3に保管

- 複数ユーザーでインフラ管理する場合
    - 各々で実行するとtfstateの整合性がとれなくなる
        - 管理対象システム1つにつき，1つのtfstateとして全員で共有するのが理想
            - 実現方法：管理対象システムとは異なるアカウントに共有S3バケットを作る

- terraformブロック
    ```
    terraform {
        ...
    }
    ```
    - terraform基本設定のブロックの，backendという属性にて指定をすることで，共有バケット設定が可能
        - 項目：backend
        - 型：block
        - 説明：バックエンドを指定．"S3"の場合は以下．
            - bucket；バケット名
            - key：キー
            - region：リージョン
            - profile：プロフィール
    - 管理外のバケットが本番にできたり，誤適用を防ぐため，"terraform管理対象"と"tfstateの保管先"は別アカウントにすることが推奨されている

- 演習：tfstateをS3へ保管する
    1. S3バケットの作成（演習なので同一アカウントで実施する）
        - マネジメントコンソールでS3のバケットを作成（世界でただ一つの命名にすること）
    2. 保管先の設定変更（保管先変更に伴い terraform init の再実行が必要）
        - アクセス許可：一時的にブロックを外す
        - アクセスポリシーを編集
            - ポリシータイプの選択：S3 Bucket Policy
            - ステートメントの追加
                - principal：TerraformのIAMユーザーを指定
                - Actions：全許可
                - ARN
    3. 適用させる
        - バケットの保存先が変更になるため`terraform init`で初期化する

### リソース一覧の確認

- tfstateファイルの操作方法について学習する
    - 今回は，Terraformで管理しているリソースの一覧の確認の仕方を学習する

- クラウド上の情報
    - クラウド上の状態情報はtfstateに記述されている

- リソース一覧の確認
    - 意味：Terraformステート（tfstate）のリソースを一覧表示する
    ```
    terraform state list [<ADDRESS>]
    ```
    - 引数
        - `<ADDRESS>`：絞り込みたいリソース名
    - メモ
        - `terraform state list`だけコマンド実行させると，作成済みのリソースが全て一覧表示される

### リソース詳細の確認

- クラウド上の情報
    - クラウド上の状態情報に加え，作成したリソース情報もtfstateに記述されている

- リソース詳細の確認
    - 意味：指定されたリソースの詳細情報を確認
    ```
    terraform state show <ADDRESS>
    ```
    - 引数
        - `<ADDRESS>`：詳細情報を確認したいリソース名

### リソース名の変更

- リソース名の変更
    - コードだけ変更してもtfstateと差分が出る
        - Terraformからすると，差分がでているということは新しいインスタンスやリソースができるということだと捉えられてしまう
        - さらに，古いものは無くなったとみなして消されてしまう
    - コードの変更に加え，tfstateも修正する必要がある

- リソース情報の移動
    - 意味：指定されたリソース詳細を移動（名前を変更できる）
    ```
    terraform state mv <SOURCE> <DESTINATION>
    ```
    - 引数
        - `<SOURCE>`：移動元のリソース名
        - `<DESTINATION>`：移動先リソース名

- 演習：リソース名の変更
    1. EC2インスタンスのリソース名を変更
        ```
        terraform state mv aws_instance.<SRC_NAME> aws_instance.<DEST_NAME>
        ```
    2. terraform plan で tfstate が変更されていることを確認
        ```
        terraform plan
        ```
    3. 元に戻す

### リソースの取り込み

- Terraformで管理していなかったリソースの取り込み
    - ケース：手作業で作成した新しいEC2を，今回Terraform管理対象にしたい場合．
        - コード追加しただけではtfstateと差分が出るため，対応内容としては不足している
        - コードに追加したいリソースを記述することに加え，tfstateにも新しいリソースを取り込む必要がある

- リソースの取り込み
    - 意味：指定されたリソース詳細を移動（新しいリソースを取り込む）
    ```
    terraform import <ADDRESS> <ID>
    ```
    - 引数
        - `<ADDRESS>`：取り込み先のリソース名
        - `<ID>`：取り込みたい稼働中リソースID

- 演習：作成済みEC2の取り込み
    1. 手動でEC2を起動
        - リソースIDだけコピーしておく
    2. 起動したEC2に相当するコードを作成
        - 1.のリソースを取り込むソースコードをmain.tfに作成する
        ```
        resource "aws_instance" "test" {
            ami = "....."
            instance_type = "......"
        }
        ```
        - 必須項目（最低限の項目）
            - ami：`terraform state show <ADDRESS>`で取得可能
            - instance_type：`terraform state show <ADDRESS>`で取得可能
    3. terraform import で tfstate へ取り込み
        - 現状のAWSのインスタンスの情報を反映していく
        ```
        terraform import aws_instance.test <リソースID>
        ```
    4. 上記3まで行えていれば，`terraform plan`コマンドを実行しても差分はでない

### リソースの削除

- リソースを管理対象外にする
    - Terraform管理下にあるリソースをTerraform管理対象外にすることを学ぶ
    - 方法
        1. ソースコードの修正
            - コード削除しただけではtfstateと差分がでる
            - tfstateと差分がある状態でapplyするとリソースが消える
        2. tfstateからリソースを削除する

- リソースの削除コマンド
    - 意味：指定されたリソースを管理対象外にする
    ```
    terraform state rm <ADDRESS>
    ```
    - 引数
        - `<ADDRESS>`：管理対象外にしたいリソース名

- 演習：手動作成EC2の削除
    1. 取り込んだEC2を管理対象外にする
        1. tfstateから削除
            ```
            terraform state rm aws_instance.test
            ```
        2. .tfコードから削除
            - 以前追加したリソース（以下）をソースコードから削除
            ```
            resource "aws_instance" "test" {
                ami = "....."
                instance_type = "......"
            }
            ```
    2. 不要となる手動作成したEC2を削除（1.を実行した段階で既に対象外にはなっている）
        - マネジメントコンソールから削除

### 現状の反映

- 手修正した内容の反映
    - クラウド上のリソースを手修正すると，コードおよびtfstateの両方とずれる
    - tfstateはクラウド上の状態を反映している情報
        - なので，こちらに最新の情報を反映させる必要がある

- 現状の反映
    - 意味：実際のクラウド上の状態をステートファイルへ反映する
    ```
    terraform refresh
    ```
    - 引数：なし

- 演習：設定差異の修正
    1. EC2にタグを手動で追加
        - マネジメントコンソールで行う
    2. terraform refresh で tfstate を最新化
    3. terraform apply でコードにあわせてEC2の状態を戻す


## メタ引数 <a id="meta-arguments"></a>

### メタ引数とは

- メタ引数とは
    - すべてのリソースに対して指定可能な特殊属性
    ```
    resource <RESOURCE_TYPE> <RESOURCE_NAME> {
        ...
    }
    ```
- 指定可能なメタ引数
    - `depends_on`  ：リソース間の依存関係を定義
    - `count`       ：指定回数複製する
    - `for_each`    ：リストをループしながらリソースを複製する
    - `lifecycle`   ：Terraformがリソースを操作するときの振る舞い定義
    - `provider`    ：プロバイダーを上書きする

### リソース依存定義（depends_on）

- Terraformリソースの依存関係制御
    - 各リソース間で参照を定義することによって，Terraform側で自動で判別される
    - しかし，リソースの中には本来暗黙的な依存関係があるにも関わらず．自動で判別されないものがあるため，そういったものを手動で依存関係を定義する必要がある

- depends_on
    - 意味：Terraformが検知できない暗黙の依存関係を定義する
    ```
    resource <RESOURCE_TYPE> <RESOURCE_NAME> {
        ...

        depends_on = [
            <ADDRESS>
        ]
    }
    ```
    - `depends_on`はどのリソースブロックの属性でも定義できる

- 暗黙の依存関係にはどんなものがあるか？
    - S3
        - パブリックアクセスブロック
        - パケットポリシー
        - 上記はリソースとしての依存関係は存在しないが，AWSの概念としては上位下位の関係がある

### 複数リソース生成（count/for_each）

- 複数リソース生成する方法
    - count     ：指定回数複製する
    - for_each  ：リストをループしながらリソースを複製する
    - 上記2つを同時に指定することはできない

- count
    - 意味：指定された数分のリソースを生成する
    ```
    resource "aws_instance" "server" {
        count = 4

        ami             = "ami-01748a72bed07727c"
        instance_type   = "t2.micro"

        tag = {
            Name = "Amazon Linux 2 server ${count.index}"
        }
    }
    ```

- 演習①：IAMユーザーを複数生成
    1. IAMユーザー（aws_iam_user）を複数生成
        ```
        resource "aws_iam_user" "user" {
            name = "<USER_NAME>"
        }
        ```
    2. 作成したIAMユーザーは削除

- for_each
    - 意味：指定されたmapまたはsetを展開しながら複数リソースを生成する
    ```
    resource "aws_vpc" "vpc" {
        cidr_block = "192.168.0.0/20"
    }

    resource "aws_subnet" "subnet" {
        for_each = {
            "192.168.1.0/24" = "ap-northeast-1a"
            "192.168.2.0/24" = "ap-northeast-1c"
            "192.168.3.0/24" = "ap-northeast-1d"
        }
        vpc_id              = aws_vpc.vpc.id
        cidr_block          = each.key
        availability_zone   = each.value
    }
    ```
    - 上記はmap形式で定義している
        - キーバリュー形式で値を指定
        - 値を取り出す場合は，each.keyもしくはeach.valueを使用する
    - 注意点
        - for_each には仕様上 list では回せない
    ```
    resource "aws_iam_user" "user" {
        for_each = toset([
            "tanaka",
            "sato"
        ])
        name = each.key
    }
    ```
    - 配列を指定したい場合，toset関数を利用してsetに変換する

- 演習②：サブネットを生成する

1. VPCを生成
    ```
    192.168.0.0/20
    ```
2. 所属するサブネットをオブジェクトで指定して複数生成
    ```
    {
        "192.168.1.0/24" = "ap-northeast-1a"
        "192.168.2.0/24" = "ap-northeast-1c"
        "192.168.3.0/24" = "ap-northeast-1d"
    }
    ```
3. 作成したVPC, サブネットは削除

### ライフサイクル

- Terraformのリソース操作
    - Terraformがコードに従って操作する方法は以下の通り
        - Create                ：クラウド上にまだ存在しないリソースを新規生成する
        - Destroy               ：クラウド上に生成したリソースを削除する
        - Update                ：クラウド上に生成済みのリソースに対して修正を行う
        - Destroy & Re-Create   ：コード変更が「Update」で対応できないので，一度クラウド上のリソースを削除して再生成する

- lifecycle
    - リソース操作の詳細制御方法を指定する
    ```
    resource <RESOURCE_TYPE> <RESOURCE_NAME> {
        ...

        lifecycle {
            create_before_destroy   = false
            prevent_destroy         = false
            ignore_changes          = [ tags ]
        }
    }
    ```
    - 詳細説明
        - create_before_destroy
            - 型：bool
            - 説明：リソース削除前に生成を行うか
            - ポイント：通常のリソースは名前が一意である必要があるため，利用する際は一意制約違反にならないようにしなければならない
        - prevent_destroy
            - 型：bool
            - 説明：削除を抑止するか
            - ポイント：RDSなど消されたくないものに付与する
        - ignore_changes
            - 型：string[]
            - 説明：指定された属性の変更反映を無視する
            - 以下のようなケースで利用
                - 将来変更するが今は無視したい場合
                - 作成したリソースが他の管理で変更されることがある場合


## リソース依存関係 <a id="dependencies-of-resource"></a>

### リソース依存関係の可視化

- リソース依存関係の可視化
    - `terraform graph`コマンドで，terraformコードからDOT形式のファイルに変換する
        - DOT形式：グラフ描画を行う言語
    - VSCodeプラグインのGraphviz Interactive Previewを用いて，DOT形式のファイルをSVG形式に変換して表示させる

- DOTファイル生成
    - 意味：リソース生成実行計画の依存関係をDOTフォーマットで標準出力
    ```
    terraform graph > <FILENAME>
    ```

- 演算：リソース依存関係の可視化
    1. DOTファイル作成
        ```
        terraform graph > sample.dot
        ```


## ループと分岐 <a id="loop-and-branch"></a>

### for文

- for文
    - Terraformのfor文は，リスト型（list, map, set）を異なるリスト型（list, map）へ変換する構文
    ```
    [for s in var.list : upper(s)]
    ```
    - var.list：変換元のリスト
    - upper(s)：変換後はすべて大文字にする

- 変換パターン
    - 変換元
        - list, set
        - map
    - 変換先
        - list
        - map
    - 上記の2×2の4パターンある
        - list,set -> list
            ```
            [for s in var.list : upper(s)]
            ```
            - 変換元が配列なので取り出す要素も1つ
            - 出力はlistなので，文全体を[]で囲う
            - 出力の要素も1つ
        - list,set -> map
            ```
            {for s in var.list : s => upper(s)}
            ```
            - 変換元が配列なので取り出す要素も1つ
            - 出力はオブジェクトなので，文全体を{}で囲う
            - 出力はキーバリューを"=>"でつなぐ
        - map -> list
            ```
            [for k, v in var.map : upper(v)]
            ```
            - 変換元がオブジェクトなのでキーバリューそれぞれ取り出す
            - 出力は配列[]
            - 出力はlistなので，出力の要素は1つ
        - map -> map
            ```
            {for k, v in var.map : k => upper(v)}
            ```
            - 変換元がオブジェクトなのでキーバリューそれぞれ取り出す
            - 出力はmapなので{}で囲う
            - 出力はキーバリューを"=>"でつなぐ

- フィルター
    ```
    [for s in var.list : upper(s) if s != ""]
    ```
    - 配列から配列の変換パターンの時に，条件に合致するものだけ出力する
    - 注意点
        - 条件分岐としてよく見る else や then は存在しないので書けない

- 演習：コンソールで動作確認
    - 確認のみ

### 3項演算子

```
var.a != "" ? var.a : "default_value"
```
- 通常の３項演算子と同じ
- 閑居ごとに分岐させたい場合は，Terraformにはif文はないので3項演算子で記述することになる


## モジュール <a id="modules"></a>

- モジュールはTerraformでも重要な機能の一つ

### モジュールとは

- モジュールとは？
    - リソース生成処理を1つの塊にして呼び出せるようにしたもの
        - プログラミングにおける「関数」のようなもの
    - モジュールについて学習する内容
        - 呼び出し方法
        - 定義方法

- モジュールの定義方法
    - 定義はこれまで学習してきたリソース作成と同じ
        - `<ROOT>`フォルダ
            - |_ `modules`フォルダ
                - |_ `<MODULE_NAME>`フォルダ
                    - |_ variables.tf   ：引数
                    - |_ main.tf        ：処理
                    - |_ outputs.tf     ：戻り値
                    - |_ README.md      ：説明
            - |_ main.tf
    - 上記のように，「関数」のように"引数", "処理", "戻り値"でファイルを分けるとわかりやすい
    - READMEガあると再利用しやすい
    - `modules`などの下に，各モジュールごとに別フォルダを作成して定義すると整理しやすい

- モジュールの呼び出し方法
    - `modules`ブロックを利用して呼び出す
        - `<ROOT>`フォルダ
            - |_ `modules`フォルダ
                - |_ `nginx_server`フォルダ
            - |_ main.tf
    - `<ROOT>.main.tf`
        ```
        module "webserver" {
            source = "./modules/nginx_server"   // モジュールへのパス
            instance_type = "t2.micro"          // 引数
        }

        output "instance_id" {
            value = module.webserver.id         // モジュールの出力時の参照
        }
        ```
    - 呼び出し方の説明
        - 作成中のTerraformのmain.tf本体側からの呼び出す時
        - moduleブロックのsource属性にモジュールへのパスを記述する
        - モジュールが引数を必要とする場合は，引数を属性として列挙する
    - 戻り値についての説明
        - モジュールの出力(output)は"."(ドット)表現(アドレス表現)で参照

### モジュールの定義と利用

- 演習：Webサーバーを構築するモジュール
    1. モジュールの作成
        - EC2を起動
        - NGINXをインストール&起動
    2. モジュールの利用
- 解答
    - `<ROOT>/modules/nginX_server/main.tf`
        ```
        resource "aws_instance" "server" {
            ami = .....                             // Amazon LinuxのAMI
            instance_type = var.instance_type
            tags = {
                Name = "TestWebServer"
            }
            user_data = <<EOF
            #!/bin/bash
            amazon-linux-extras install -y nginx1.12
            systemctl start nginx
            EOF
        }
        ```

    - `<ROOT>/modules/nginX_server/variables.tf`
        ```
        variable "instance_type" {
            type = string
        }
        ```

    - `<ROOT>/modules/nginX_server/output.tf`
        ```
        output "instance_id" {
            value = aws_instance.server.id
        }
        ```

    - `<ROOT>/main.tf`
        ```
        terraform {
            required_version = ">=0.13"
            required_providers {
                aws = {
                    source = "hashicorp/aws"
                    version = ">3.0"
                }
            }
        }

        provider "aws" {
            profile = "terraform"
            region = "ap-northeast-1"
        }

        module "webserver" {
            source = "./modules/nginx_server"
            instance_type = "t2.micro"
        }

        // 以下の記述により，モジュールの出力結果を取り出すことが可能
        output "web_server_id" {
            value = module.webserver.instance_id
        }
        ```