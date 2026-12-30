This project is only for Japanese.

<このプロジェクトの概要>
micro:bitから、画面のスクロールと、ショートカットの呼び出しを行います。
また、現在の気温を取得します。(※1)
Bボタンに上スクロール、Aボタンに下スクロール、Pin1にCtrl+Windows+Tのショートカットを割り当てています。(※2)
※1
micro:bitの気温センサーは、micro:bitの出す熱によってぶれると言われています。
また、主目的がマウスなので、手で温まる可能性があります。
※2
Microsoft Power Toysによって追加される、ウィンドウを最前面に固定するためのショートカットです。
Always On Topという機能を有効化する必要があります。
linux版では無効化されています。

<実行が確認された環境>
windows10 Pro 22H2(ESUを使用しています),Ubuntu 26.04,windows11 23H2
micro:bit v1.5
python 3.14

<セットアップ方法>
Microsoft Make Codeの公式micro:bitコードエディタから、プロジェクトを作成してください。
Java Scriptの編集エディタに、microbit.jsをコピーペーストしてください。
左下のダウンロードボタンからhex形式に書き出し、それをmicro:bitにインポートしてください。
windowsの方は、pipから、pyserial, pyautoguiをインストールしてください。
batファイル/shファイルとpyファイルを同一階層に置いてください。
batファイル/shファイルを実行し、micro:bitのポートと接続してください。シリアル通信が開始されます。