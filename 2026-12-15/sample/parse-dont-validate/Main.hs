{-# OPTIONS_GHC -Wunused-imports #-}

module Main (main) where

import UserId (UserIdStr, parseUserId, unUserId)

-- | UserIdStr を受け取るので、検証済みなのが型からわかる (再検証不要)
suspendAccount :: UserIdStr -> IO ()
suspendAccount uid = putStrLn $ "suspend: " ++ unUserId uid

-- | 境界 (Controller): 入力を 1 回だけパースして、検証済みの UserIdStr を後続に渡す
main :: IO ()
main = do
  case parseUserId "AB1234" of
    Right uid -> suspendAccount uid
    Left err -> putStrLn err
  case parseUserId "ab1234" of -- エラー
    Right uid -> suspendAccount uid
    Left err -> putStrLn err

-- suspendAccount (UserIdStr "AB2345") -- 値コンストラクタは非公開なのでコンパイルエラー
