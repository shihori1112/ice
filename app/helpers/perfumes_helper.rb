module PerfumesHelper
      # タイプID → ディレクトリ用スラッグ
  def type_slug(type_id)
    {
      1 => "kirakira-candy",
      2 => "funwari-milk",
      3 => "yurayura-sugar",
      4 => "waiwai-marshmallow",
      5 => "tokimeki-berry"
    }[type_id]
  end

  # タイプIDに対応する画像の実在パス（拡張子自動検出）
  # 見つからなければプレースホルダーにフォールバック
  def result_image_path(type_id)
    slug = type_slug(type_id)
    return placeholder_image_url unless slug

    base = "styles/#{slug}/#{type_id}" # 例: styles/kirakira-candy/1
    exts = %w[jpg jpeg png webp avif]

    logical = exts.map { |ext| "#{base}.#{ext}" }.find { |lp| asset_exist?(lp) }
    logical ? image_path(logical) : placeholder_image_url
  end

  # Sprockets（開発）/Manifest（本番）両対応の存在チェック
  def asset_exist?(logical_path)
    if Rails.application.assets&.find_asset(logical_path) # 開発: Sprockets
      true
    elsif (manifest = Rails.application.assets_manifest).present? # 本番: manifest.json
      manifest.assets[logical_path].present?
    else
      false
    end
  end

  # プレースホルダー（任意で差し替えOK）
  # 例: app/assets/images/snacks/placeholder.jpg を用意
  def placeholder_image_url
    # 置いていない場合は外部でもOK（社外ネットワークでブロックされる環境ならローカル推奨）
    if asset_exist?("snacks/placeholder.jpg")
      image_path("snacks/placeholder.jpg")
    else
      # 外部の簡易プレースホルダー
      "https://placehold.co/800x500?text=Snack+Image"
    end
  end
end