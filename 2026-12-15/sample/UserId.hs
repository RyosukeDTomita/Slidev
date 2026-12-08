{-# OPTIONS_GHC -Wunused-imports #-}

--   スライド「Parse, don't validate」
--   単体では実行しない。parse-dont-validate.hs から使う (runghc parse-dont-validate.hs)
module UserId (UserId, parseUserId, unUserId) where -- コンストラクタは非公開

import Text.Regex.TDFA ((=~))

newtype UserId = UserId String
  deriving (Show)

parseUserId :: String -> Either String UserId
parseUserId s
  | s =~ "^[A-Z]{2}[0-9]{4}$" = Right $ UserId s
  | otherwise = Left $ "invalid user id: " ++ s

unUserId :: UserId -> String
unUserId (UserId s) = s
