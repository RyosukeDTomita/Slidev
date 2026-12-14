{-# OPTIONS_GHC -Wunused-imports #-}
{-# OPTIONS_GHC -fplugin=LiquidHaskell #-}

module UserId (UserIdStr, parseUserId) where

import Text.Regex.TDFA ((=~))

-- ユーザIDが6文字であることを示す型
{-@ newtype UserIdStr = UserIdStr {str :: {v:String | len v == 6}} @-}
newtype UserIdStr = UserIdStr String
  deriving (Show)

-- パーサー
parseUserId :: String -> Either String UserIdStr
parseUserId s
  | s =~ "[A-Z]{2}[0-9]{4}" = Right $ UserIdStr s -- 正規表現がそもそもLiquid Haskellが検証できず落ちる
  | otherwise = Left $ "invalid user id: " ++ s
