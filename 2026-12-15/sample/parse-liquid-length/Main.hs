{-# OPTIONS_GHC -Wunused-imports #-}

module Main (main) where

import UserId (parseUserId)

main :: IO ()
main =
  mapM_
    (\s -> putStrLn $ show s ++ " -> " ++ show (parseUserId s))
    [ "AB1234",
      "ab1234",
      "AB123",
      "AB1234' OR '1'='1"
    ]
