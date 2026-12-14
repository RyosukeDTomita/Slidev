{-# OPTIONS_GHC -Wunused-imports #-}

module Main (main) where

import Data.Either (isLeft, isRight)
import Test.Hspec (Spec, describe, hspec, it, shouldSatisfy)
import UserId (parseUserId)

spec :: Spec
spec = describe "parseUserId" $ do
  -- 質の悪いテストケースだけだと全て通り、誤りを見逃す
  it "\"AB1234\" は通す" $ parseUserId "AB1234" `shouldSatisfy` isRight
  it "\"A1234\" は弾く" $ parseUserId "A1234" `shouldSatisfy` isLeft
  it "\"ab1234\" は弾く" $ parseUserId "ab1234" `shouldSatisfy` isLeft
  -- 部分一致で通ってしまう入力を試して初めて誤りに気づく
  it "\"AB1234' OR '1'='1\" は弾く" $ parseUserId "AB1234' OR '1'='1" `shouldSatisfy` isLeft -- Right で落ちる

main :: IO ()
main = hspec spec
