class Store < ApplicationRecord
  # --- nameカラムのバリデーションの設定 ---
  validates :name, presence: true,                  # 空白禁止
                   uniqueness: { scope: :user_id }, # 同一ユーザー内で重複禁止
                   length: { maximum: 30 }          # 30文字以内

  # --- バリデーション前に実行 ---
  before_validation :normalize_name

  # --- Storeモデルのアソシエーション ---
  belongs_to :user
  has_many :purchases, dependent: :nullify # store削除時にpurchases.store_idをnil

  # --- ransack設定 Storeモデルのnameカラムのみ検索許可 ---
  def self.ransackable_attributes(auth_object = nil)
    %w[name]
  end

  # --- ransack設定 Storeモデルの関連テーブル経由の検索は許可しない（ransack 6から明示的な定義が必須） ---
  def self.ransackable_associations(auth_object = nil)
    []
  end

  private

  # --- 前後の空白削除と空ならnilにする処理 ---
  def normalize_name
    self.name = name&.gsub(/\A[[:space:]]+|[[:space:]]+\z/, "")   # 全角半角空白削除
    self.name = nil if name.blank?                                # 空ならnil
  end
end
