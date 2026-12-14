{-# OPTIONS_GHC -Wunused-imports #-}

--   スライド「バリデーションは、チェック済みであるかわかりにくい」
--   実行: runghc validate.hs  (parse-dont-validate/Main.hs と比較する)
module Main (main) where

import Text.Regex.TDFA ((=~))

isValidUserId :: String -> Bool
isValidUserId s = s =~ "^[A-Z]{2}[0-9]{4}$"

-- | バリデーション済みの値を使う関数
suspendAccount :: String -> IO ()
suspendAccount uid = putStrLn $ "suspend: " ++ uid

-- | バリデーションしてから渡す
controller :: String -> IO ()
controller raw
  | isValidUserId raw = suspendAccount raw
  | otherwise = putStrLn $ "invalid user id: " ++ raw

main :: IO ()
main = do
  controller "AB1234"
  controller "' OR '1'='1"
  suspendAccount "' OR '1'='1" -- 検証を通さずに呼べてしまうが、コンパイルは通る
