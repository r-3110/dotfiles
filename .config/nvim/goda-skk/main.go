// Package main は Neovim で使う goda-skk と goda-cmp を一つのバイナリにまとめる。
//
// # ビルドと設定
//
// lua/plugins/goda-skk.lua が起動時に設定の変更を検出し、共有バイナリを再ビルドする。
// 起動中の Neovim で手動ビルドする場合は、SKK をオフにして次のコマンドを実行する。
//
//	:call goda#rebuild('cmp')
//
// 入力の切り替えは lua/config/keymaps.lua、候補の操作は lua/plugins/goda-skk.lua、
// 読みの入力中と変換中に Blink の補完を止める条件は lua/plugins/blink.cmp.lua で設定する。
//
// # 動作確認
//
// 挿入モードで Ctrl+j を押し、Kanji と入力する。▽かんじの段階で補完候補が出る。
// Ctrl+n / Ctrl+p で候補を選び、Ctrl+y で確定する。Space で漢字に変換した場合は
// Enter で改行せずに確定できる。変換や補完が動かないときは :echo goda#log() を確認する。
package main

import (
	"log"
	"runtime"

	"github.com/Shougo/goda-cmp-ui-pum.vim/ext/ui/pum"
	"github.com/Shougo/goda-cmp.vim/cmp"
	"github.com/Shougo/goda-skk.vim/cmp/source/skk"
	"github.com/Shougo/goda-skk.vim/cmp/source/skkokuri"
	"github.com/Shougo/goda-skk.vim/dictionary/google"
	"github.com/Shougo/goda-skk.vim/engine"
)

func main() {
	paths, userDictionary := dictionaries()
	sources := make([]engine.Dictionary, 0, len(paths)+1)

	// 空の文字コード指定で、辞書ごとに UTF-8 と EUC-JP を自動判定する。
	for _, path := range paths {
		sources = append(sources, engine.NewJisyo(path, ""))
	}
	// 送り仮名のない読みを変換するときは、ローカル辞書に候補があっても読みを
	// Google に送る。返った候補はローカル辞書の候補の後に並ぶ。
	sources = append(sources, google.New(google.Params{}))

	input, err := engine.New(engine.Config{
		Dictionaries:   sources,
		UserDictionary: userDictionary,
		EggLikeNewline: true,
	})
	if err != nil {
		log.Fatal(err)
	}

	// 変換と補完で同じ入力状態を共有し、補完で確定した語もユーザー辞書に学習させる。
	// skk は読みの前方一致（▽かん → 漢字）、skkokuri は送り仮名付きの候補（▽おくり → 送り）。
	completion := cmp.New()
	completion.AddUI(pum.New())
	completion.AddSource(skk.New(input, skk.Params{}))
	completion.AddSource(skkokuri.New(input, skkokuri.Params{}))
	skkSources := []string{"skk", "skkokuri"}
	completion.PatchGlobal(cmp.Config{
		UI:      "pum",
		Sources: skkSources,
		// Ex コマンド、前方・後方検索、input()、式レジスタでも同じ補完を使う。
		CmdlineSources: map[string][]string{
			":": skkSources,
			"/": skkSources,
			"?": skkSources,
			"@": skkSources,
			"=": skkSources,
		},
		// 読みと変換候補は表記が異なるため、文字列による絞り込みを無効にする。
		// SKK の候補順を保ち、自動補完は先頭の ▽ を含めて 9 文字までに制限する。
		SourceOptions: map[string]cmp.SourceOption{
			"_":        {Matchers: []string{}, Sorters: []string{}, MaxAutoCompleteLength: new(9)},
			"skk":      {Mark: "SKK"},
			"skkokuri": {Mark: "SKK*"},
		},
	})
	completion.Main(input)
}

// 検索順の辞書パスと、学習結果を書き込む UTF-8 のユーザー辞書パスを返す。
// macOS では ~/.skk 配下の辞書を使う。その他の環境では WSL のドライブ構成を前提に、
// C ドライブの基本辞書と F ドライブの共有ユーザー辞書を使う。
// macOS の ~/.skkeleton は移行前から使っているユーザー辞書のファイル名。
func dictionaries() ([]string, string) {
	if runtime.GOOS == "darwin" {
		const prefix = "~/.skk/share/skk/SKK-JISYO."

		return []string{
			prefix + "L",
			prefix + "jinmei",
			prefix + "fullname",
			prefix + "propernoun",
			prefix + "geo",
			prefix + "station",
			prefix + "zipcode",
			prefix + "office.zipcode",
			prefix + "okinawa",
			prefix + "law",
			prefix + "edict",
			prefix + "pinyin",
			prefix + "china_taiwan",
			prefix + "emoji",
			prefix + "mazegaki",
			prefix + "itaiji",
			prefix + "itaiji.JIS3_4",
			prefix + "JIS2",
			prefix + "JIS3_4",
			prefix + "JIS2004",
		}, "~/.skkeleton"
	}

	return []string{"/mnt/c/Users/Ryo/SKK-JISYO.L"}, "/mnt/f/mydata/google-drive-share/skk/.userdict"
}
