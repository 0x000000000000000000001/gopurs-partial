module Test.Main where

import Prelude

import Effect (Effect)
import Effect.Exception (catchException, message)
import Partial (crash, crashWith)
import Partial.Unsafe (unsafeCrashWith, unsafePartial)
import Test.Assert (assertEqual, assertThrows)

f :: Partial => Int -> Int
f 0 = 0
f _ = crashWith "f: partial function"

headPartial :: forall a. Partial => Array a -> a
headPartial [x] = x
headPartial _ = crashWith "headPartial: expected singleton"

safely :: Int
safely = unsafePartial (f 0)

expectCrashMessage :: forall a. Show a => String -> (Unit -> a) -> Effect Unit
expectCrashMessage expected thunk = do
  actual <- catchException (pure <<< message) do
    u <- pure unit
    pure ("NO_EXCEPTION: " <> show (thunk u))
  assertEqual { actual, expected }

main :: Effect Unit
main = do
  assertEqual { actual: safely, expected: 0 }
  assertEqual { actual: unsafePartial (headPartial [42]), expected: 42 }
  assertEqual { actual: unsafePartial (headPartial ["ok"]), expected: "ok" }
  assertEqual { actual: unsafePartial (headPartial [{ k: 1 }]), expected: { k: 1 } }

  assertThrows \_ -> unsafePartial (f 1)
  assertThrows \_ -> (unsafePartial crash :: Int)
  assertThrows \_ -> (unsafeCrashWith "boom" :: String)

  expectCrashMessage "f: partial function" \_ -> unsafePartial (f 1)
  expectCrashMessage "Partial.crash: partial function" \_ -> (unsafePartial crash :: Int)
  expectCrashMessage "boom" \_ -> (unsafeCrashWith "boom" :: String)
  expectCrashMessage "headPartial: expected singleton" \_ -> unsafePartial (headPartial ([] :: Array Int))
