module Frontend.LocalStorage
  ( sessionStorageGet
  , sessionStorageSet
  , sessionStorageRemove
  , getUrlQueryParam
  ) where

import Control.Monad (mfilter)
import Data.Functor (void)
import Data.Text (Text)
import Data.Text qualified as T

import Language.Javascript.JSaddle (JSM, fromJSVal, jsg, new, (!), (#))

-- | Reads a non-empty value from browser @sessionStorage@ (tab-scoped),
-- returning 'Nothing' if the key is absent or empty.
sessionStorageGet :: Text -> JSM (Maybe Text)
sessionStorageGet key = do
  val <- jsg ("sessionStorage" :: Text) # ("getItem" :: Text) $ [key]
  mfilter (not . T.null) <$> fromJSVal val

-- | Writes a key-value pair to browser @sessionStorage@ (tab-scoped).
sessionStorageSet :: Text -> Text -> JSM ()
sessionStorageSet key val =
  void $ jsg ("sessionStorage" :: Text) # ("setItem" :: Text) $ [key, val]

-- | Removes a key from browser @sessionStorage@ (tab-scoped).
sessionStorageRemove :: Text -> JSM ()
sessionStorageRemove key =
  void $ jsg ("sessionStorage" :: Text) # ("removeItem" :: Text) $ [key]

-- | Reads a non-empty query parameter from @window.location.search@.
getUrlQueryParam :: Text -> JSM (Maybe Text)
getUrlQueryParam key = do
  search <- jsg ("window" :: Text) ! ("location" :: Text) ! ("search" :: Text)
  params <- new (jsg ("URLSearchParams" :: Text)) [search]
  val <- params # ("get" :: Text) $ [key]
  mfilter (not . T.null) <$> fromJSVal val
