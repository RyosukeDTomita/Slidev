{-# OPTIONS_GHC -Wunused-imports #-}
{-# OPTIONS_GHC -fplugin=LiquidHaskell #-}

module UserId (parseUserId) where

-- ユーザIDが6文字であることを示す型
{-@ type UserIdStr = {v:String | len v == 6} @-}

-- パーサー
{-@ parseUserId :: String -> Either String UserIdStr @-}
parseUserId :: String -> Either String String
parseUserId s
  | length s >= 6 = Right s -- 6文字でない入力を通してしまう
  | otherwise = Left $ "invalid user id: " ++ s
