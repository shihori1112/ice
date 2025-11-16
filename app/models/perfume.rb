class Perfume < ApplicationRecord
  # 結果タイプ（1..5） → 名前 & 説明
  RESULT_NAMES = {
    1 => "きらきらキャンディータイプ",
    2 => "ふんわりミルクタイプ",
    3 => "ゆらゆらシュガータイプ",
    4 => "わいわいマシュマロタイプ",
    5 => "ときめきベリータイプ"
  }.freeze

  RESULT_DESC = {
    1 => "元気いっぱいで太陽みたいな人",
    2 => "優しくて包み込むような優しい人",
    3 => "のんびりマイペース。",
    4 => "みんなと笑い合うのがすき。ムードメーカー",
    5 => "ロマンチックで感受性豊か"
  }.freeze

  # 各質問・選択肢 → 加点先タイプ（2つずつ）
  # 値は [タイプ番号, タイプ番号] の配列
  MAPPING = {
    1 => {
      "A" => [1, 4], # 元気いっぱい
      "B" => [2, 5], # 癒されたい
      "C" => [3, 5], # 集中したい
      "D" => [1, 4], # ワイワイ
      "E" => [2, 3], # 静かにのんびり
    },
    2 => {
      "A" => [2, 3], # おうちでまったり
      "B" => [1, 5], # 学校・職場
      "C" => [3, 5], # 静かな場所
      "D" => [1, 4], # 外出/移動
      "E" => [2, 4], # 友達や家族
    },
    3 => {
      "A" => [1, 4], # すぐ食べたい
      "B" => [2, 5], # 香りや食感
      "C" => [3, 5], # 考え事
      "D" => [1, 4], # シェア
      "E" => [2, 3], # 飲み物とじっくり
    },
    4 => {
      "A" => [1, 4], # 元気が出る泉
      "B" => [2, 5], # ふわふわ雲
      "C" => [3, 5], # 透明キャンディ研究所
      "D" => [3, 4], # 月明かりの広場
      "E" => [2, 3], # 静かな森カフェ
    },
    5 => {
      "A" => [1, 5], # 甘くて幸せ
      "B" => [1, 4], # しょっぱい/食感
      "C" => [3, 5], # さっぱり
      "D" => [2, 3], # 優しい味
      "E" => [1, 5], # 辛い刺激
    }
  }.freeze

  # 回答配列（"A".."E"）
  def answers
    [question1, question2, question3, question4, question5]
  end

  # タイプ毎の合計点 {1=>x, ... 5=>y}
  def type_counts
    counts = Hash.new(0)
    answers.each_with_index do |ans, idx|
      q_no = idx + 1
      next if ans.blank?
      MAPPING[q_no][ans]&.each { |tid| counts[tid] += 1 }
    end
    (1..5).each { |tid| counts[tid] ||= 0 }
    counts
  end
    # 追加されていない場合は定義
    RESULT_RECOMMENDS = {
    1 => ["ラムネ", "フルーツキャンディ", "ソーダグミ"],
    2 => ["ミルククッキー", "バウムクーヘン", "ホワイトチョコ"],
    3 => ["ビターチョコ", "アーモンド", "プレッツェル"],
    4 => ["マシュマロ", "ポップコーン", "うす塩スナック"],
    5 => ["いちごグミ", "ベリータルト", "フルーツヨーグルト"]
    }.freeze

    RESULT_PUNS = {
    1 => "飴(あめ)だけに、雨の日でも気分は晴れ！",
    2 => "ミルクでぎゅう(牛)っと幸せチャージ。",
    3 => "シュガーだけに、しゅがっと(すぐ)元気回復！",
    4 => "マシュまろやかに、場も丸〜くおさまる♪",
    5 => "ベリーだけにveryときめく一日へ！"
    }.freeze

    def top_result
    sid, cnt = type_counts.sort_by { |(tid, c)| [-c, tid] }.first
    {
        id: sid,
        name: RESULT_NAMES[sid],
        desc: RESULT_DESC[sid],
        count: cnt,
        recommends: RESULT_RECOMMENDS[sid], # ← ここがnilだとビューで落ちる
        pun: RESULT_PUNS[sid]
    }
    end

  

  # （任意）Top3も欲しければこれを使う
  def top3_results
    type_counts
      .sort_by { |(tid, c)| [-c, tid] }
      .first(3)
      .map { |tid, c| { id: tid, name: RESULT_NAMES[tid], desc: RESULT_DESC[tid], count: c } }
  end

  # 全問必須にしたい場合は有効化
  validates :question1, :question2, :question3, :question4, :question5, presence: true
end
