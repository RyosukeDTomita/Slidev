{-# OPTIONS_GHC -Wunused-imports #-}

module UserId (UserIdStr, parseUserId, unUserId) where -- 値コンストラクタは非公開

import Text.Regex.TDFA ((=~))

-- | 新しい型を作成
newtype UserIdStr = UserIdStr String
  deriving (Show)

-- | パーサー
parseUserId :: String -> Either String UserIdStr
parseUserId s
  | s =~ "[A-Z]{2}[0-9]{4}" = Right $ UserIdStr s -- 先頭の ^ と末尾の $ を書き忘れたがコンパイルは通る
  | otherwise = Left $ "invalid user id: " ++ s

-- | 中身の String を取り出す
unUserId :: UserIdStr -> String
unUserId (UserIdStr s) = s
