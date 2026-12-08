{-# LANGUAGE OverloadedStrings #-}
{-# OPTIONS_GHC -Wunused-imports #-}

--   スライド「入力チェックをしないとどうなるか?」
--   実行: runghc sql-injection.hs
module Main (main) where

import Data.String (fromString)
import Database.SQLite.Simple (Connection, FromRow (..), close, execute_, field, open, query_)

data User = User
  { userId :: String,
    userName :: String
  }
  deriving (Show)

instance FromRow User where
  fromRow = User <$> field <*> field

-- | 入力チェックをせずに文字列連結でクエリを組み立てる (悪い例)
getUser :: Connection -> String -> IO [User]
getUser conn uid =
  query_ conn $
    fromString $
      "SELECT * FROM users WHERE id = '" ++ uid ++ "'"

setup :: Connection -> IO ()
setup conn = do
  execute_ conn "CREATE TABLE users (id TEXT PRIMARY KEY, name TEXT)"
  execute_ conn "INSERT INTO users VALUES ('AB1234', 'sigma'), ('CD5678', 'alice'), ('EF9012', 'bob')"

main :: IO ()
main = do
  conn <- open ":memory:"
  setup conn
  putStrLn "正常な入力: AB1234"
  mapM_ print =<< getUser conn "AB1234"
  putStrLn "悪意ある入力: ' OR '1'='1"
  mapM_ print =<< getUser conn "' OR '1'='1" -- 全件が返る
  close conn
