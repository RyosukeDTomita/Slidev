{-# OPTIONS_GHC -Wunused-imports #-}

--   スライド「非連続だと「境界」がわからない例: 正規表現の穴」
--   実行: runghc regex-hole.hs
module Main (main) where

import Text.Regex.TDFA ((=~))

newtype UserId = UserId String
  deriving (Show)

parseUserId :: String -> Either String UserId
parseUserId s
  | s =~ "[A-Z]{2}[0-9]{4}" = Right $ UserId s
  -- \^ と $ を書き忘れた!
  | otherwise = Left $ "invalid user id: " ++ s

main :: IO ()
main =
  mapM_
    (\s -> putStrLn $ show s ++ " -> " ++ show (parseUserId s))
    [ "AB1234",
      "A1234",
      "ab1234",
      "AB1234' OR '1'='1" -- 通ってしまう
    ]
