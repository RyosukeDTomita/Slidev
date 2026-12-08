{-# OPTIONS_GHC -Wunused-imports #-}

--   スライド「6文字という制約を型で表現できない?」
--   実行: runghc smart-constructor.hs
module Main (main) where

import Text.Regex.TDFA ((=~))

-- | 案1 validation: 使う側で毎回 6 文字かチェックする
isValidUserId :: String -> Bool
isValidUserId s = length s == 6 && s =~ "^[A-Z]{2}[0-9]{4}$"

-- | 案2 スマートコンストラクタ: 生成時に 1 回だけチェックし、結果を型に残す
--   (本来は別モジュールに置いてコンストラクタを非公開にする。UserId.hs を参照)
newtype UserId = UserId String
  deriving (Show)

mkUserId :: String -> Maybe UserId
mkUserId s
  | length s == 6 && s =~ "^[A-Z]{2}[0-9]{4}$" = Just $ UserId s
  | otherwise = Nothing

main :: IO ()
main = do
  print $ map isValidUserId ["AB1234", "xAB1234"]
  print $ map mkUserId ["AB1234", "xAB1234"]
