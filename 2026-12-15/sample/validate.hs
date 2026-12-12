{-# OPTIONS_GHC -Wunused-imports #-}

--   スライド「バリデーションは、チェック済みであるかわかりにくい」
--   実行: runghc validate.hs  (parse-dont-validate/Main.hs と比較する)
module Main (main) where

import Text.Regex.TDFA ((=~))

isValidUserId :: String -> Bool
isValidUserId s = s =~ "^[A-Z]{2}[0-9]{4}$"

-- | String を受け取るので、検証済みかは型からわからない
suspendAccount :: String -> IO ()
suspendAccount uid = putStrLn $ "suspend: " ++ uid

-- | 境界 (Controller) でバリデーションしてから渡す
controller :: String -> IO ()
controller raw
  | isValidUserId raw = suspendAccount raw
  | otherwise = putStrLn $ "invalid user id: " ++ raw

main :: IO ()
main = do
  controller "AB1234"
  controller "' OR '1'='1"
  suspendAccount "' OR '1'='1" -- 検証を通さずに呼べてしまうが、コンパイルは通る
