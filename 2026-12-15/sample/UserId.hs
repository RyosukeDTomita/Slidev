{-# OPTIONS_GHC -Wunused-imports #-}

--   スライド「Parse, don't validate」
--   単体では実行しない。parse-dont-validate.hs から使う (runghc parse-dont-validate.hs)
module UserId (UserIdStr, parseUserId, unUserId) where -- コンストラクタは非公開

import Text.Regex.TDFA ((=~))

newtype UserIdStr = UserIdStr String
  deriving (Show)

parseUserId :: String -> Either String UserIdStr
parseUserId s
  | s =~ "^[A-Z]{2}[0-9]{4}$" = Right $ UserIdStr s
  | otherwise = Left $ "invalid user id: " ++ s

unUserId :: UserIdStr -> String
unUserId (UserIdStr s) = s
