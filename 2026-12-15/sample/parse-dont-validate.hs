{-# OPTIONS_GHC -Wunused-imports #-}

--   スライド「Parse, don't validate」「チェックは境界で1回だけになった」
--   実行: runghc parse-dont-validate.hs
module Main (main) where

import UserId (UserId, parseUserId, unUserId)

-- | UserId を受け取るので、検証済みなのが型からわかる (再検証不要)
suspendAccount :: UserId -> IO ()
suspendAccount uid = putStrLn $ "suspend: " ++ unUserId uid

-- | 境界 (Controller) で 1 回だけパースする
controller :: String -> IO ()
controller raw =
  case parseUserId raw of
    Right uid -> suspendAccount uid
    Left err -> putStrLn err

main :: IO ()
main = do
  controller "AB1234"
  controller "' OR '1'='1"

-- suspendAccount (UserId "x") -- コンストラクタは非公開なのでコンパイルエラー
