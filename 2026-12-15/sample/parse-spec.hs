{-# OPTIONS_GHC -Wunused-imports #-}

--   スライド未掲載 (桁数を間違えたパーサーを境界値テストで見つける例)
--   実行: runghc parse-spec.hs  (桁数を {3} と間違えているので両方落ちる)
module Main (main) where

import Data.Either (isLeft, isRight)
import Test.Hspec (Spec, describe, hspec, it, shouldSatisfy)
import Text.Regex.TDFA ((=~))

newtype UserIdStr = UserIdStr String
  deriving (Show)

parseUserId :: String -> Either String UserIdStr
parseUserId s
  | s =~ "^[A-Z]{2}[0-9]{3}$" = Right $ UserIdStr s -- 4と3を間違えたがコンパイルは通る
  | otherwise = Left $ "invalid user id: " ++ s

spec :: Spec
spec = describe "parseUserId" $ do
  it "数字3桁は弾く" $ parseUserId "AB123" `shouldSatisfy` isLeft -- Right で落ちる
  it "数字4桁は通す" $ parseUserId "AB1234" `shouldSatisfy` isRight -- Left で落ちる

main :: IO ()
main = hspec spec
