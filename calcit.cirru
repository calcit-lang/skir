
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |skir
  :entries $ {} $ :default
    {}
      :description "||Node.js HTTP server and client toolkit smoke entry"
      :init-fn 'skir.app.main/main!
      :mode :js
      :reload-fn 'skir.app.main/reload!
      :target :node
      :feature-policy $ {}
      :modules $ [] |respo-router.calcit/ |js-ffi/
      :type-slots $ {}
  :files $ {}
    'skir.app.main $ %{} 'FileEntry
      :defs $ {}
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            skir/create-typed-server! render! $ .assoc skir/default-options :after-start $ fn (options)
              fn-type $ Fn schema/ServerOptions $ -> Unit
              println |options options
              , &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (clear!) (println |Reload!) (run-task!)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io)
        'render! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render! (req _res)
            ; println |Requests: $ to-lispy-string req
            ; println |Url: (:url req) (:path req) (:querystring req) (:query req)
            ; js/console.log (:original-request req) res
            let
                page $ :path $ parse-address-typed (:url req) router-rules
                route $ .unwrap-or (nth page 0)
                  respo-router.schema/RouteStep :unmatched $ []
              println |Route: route
              match route
                (:matched entry)
                  match (:name entry)
                    :callback $ assert-type
                      schema/DeferredResponse :start $ fn (send!)
                        delay! 3 $ fn ()
                          send! $ schema/Response :code 200 :message None :headers ({}) :body $ Some "|slow response finished!"
                          , &unit
                      , schema/ResponseAction
                    :json $ assert-type
                      let
                          body $ js-ffi.contract/expect-string |JSON.stringify $ js/JSON.stringify
                            js-object (:status :ok) (:message |good)
                        schema/Response :code 200 :message None :headers
                          {} $ :Content-Type :application/json
                          , :body $ Some body
                      , schema/ResponseAction
                    :edn $ assert-type
                      let
                          body $ format-cirru-edn $ {} (:status :ok) (:message |good)
                        schema/Response :code 200 :message None :headers
                          {} $ :Content-Type :application/edn
                          , :body $ Some body
                      , schema/ResponseAction
                    :html $ assert-type
                      schema/Response :code 200 :message None :headers
                        {} $ :Content-Type :text/html
                        , :body $ Some "|<div><h2>Heading</h2> this is HTML</div>"
                      , schema/ResponseAction
                    :promise $ assert-type
                      schema/DeferredResponse :start $ fn (send!)
                        delay! 3 $ fn ()
                          send! $ schema/Response :code 200 :message None :headers ({}) :body $ Some "|Message from promise"
                          , &unit
                      , schema/ResponseAction
                    :effect $ assert-type
                      do (println |effect)
                        schema/Response :code 202 :message None :headers ({}) :body $ Some :effect
                      , schema/ResponseAction
                    :body $ assert-type
                      schema/DeferredResponse :start $ fn (send!)
                        match (:original-request req)
                          (:some raw-request)
                            collect-body-str raw-request $ Some $ fn (body) (println |BODY: body)
                              send! $ schema/Response :code 200 :message None :headers ({}) :body $ Some :body
                              , &unit
                          (:none)
                            send! $ schema/Response :code 400 :message None :headers ({}) :body $ Some "|Missing request body source"
                        , &unit
                      , schema/ResponseAction
                    :error $ assert-type
                      schema/Response :code 200 :message None :headers ({}) :body $ Some |error
                      , schema/ResponseAction
                    :throw-error $ raise "|Custom error"
                    _ $ assert-type
                      schema/Response :code 404 :message (Some "|Page not found") :headers ({}) :body $ Some $ str "|404 page for "
                        to-lispy-string $ map page $ fn (step)
                          match step
                            (:matched matched)
                              list-to-tuple (:name matched) (:params matched)
                            (:unmatched paths) (respo-router.schema/RouteTuple :404 paths)
                      , schema/ResponseAction
                (:unmatched paths)
                  assert-type
                    schema/Response :code 404 :message (Some "|No matched route") :headers ({}) :body $ Some $ str paths
                    , schema/ResponseAction
          :examples $ []
          :schema $ quote $ Fn schema/Request js-ffi.node/NodeServerResponseHost (-> schema/ResponseAction) (:features :io :js-ffi)
        'router-rules $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def router-rules
            []
              respo-router.schema/RouteRule :name :home :pattern $ [] |home
              respo-router.schema/RouteRule :name :callback :pattern $ [] |callback
              respo-router.schema/RouteRule :name :html :pattern $ [] |html
              respo-router.schema/RouteRule :name :json :pattern $ [] |json
              respo-router.schema/RouteRule :name :edn :pattern $ [] |edn
              respo-router.schema/RouteRule :name :promise :pattern $ [] |promise
              respo-router.schema/RouteRule :name :body :pattern $ [] |body
              respo-router.schema/RouteRule :name :error :pattern $ [] |error
              respo-router.schema/RouteRule :name :effect :pattern $ [] |effect
              respo-router.schema/RouteRule :name :throw-error :pattern $ [] |throw-error
          :examples $ []
          :schema $ quote $ List respo-router.schema/RouteRule
        'run-task! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn run-task! () (try-request!)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io)
        'try-request! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn try-request! ()
            fetch! |http://localhost:4000 $ fn (response) (println)
              println |Response: $ to-lispy-string response
              , &unit
            fetch! |http://localhost:4000/callback $ fn (response) (println)
              println |Response: $ to-lispy-string response
              , &unit
            fetch! |http://localhost:4000/promise $ fn (response) (println)
              println |Response: $ to-lispy-string response
              , &unit
            fetch! |http://localhost:4000/channel $ fn (response) (println)
              println |Response: $ to-lispy-string response
              , &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns skir.app.main
          :require (skir.core :as skir) (skir.schema :as schema) (js-ffi.shared :as shared)
            skir.client :refer $ fetch!
            skir.util :refer $ clear! delay! collect-body-str promise-create
            respo-router.parser :refer $ parse-address-typed list-to-tuple
            |fs :as fs
            |path :as path
            skir.router :as router
    'skir.client $ %{} 'FileEntry
      :defs $ {}
        'collect-response-data! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn collect-response-data! (res cb!) (node/response-body-text res cb!) &unit
          :examples $ []
          :schema $ quote $ Fn node/NodeIncomingResponseHost
            Fn String $ -> Unit
            -> Unit
            :features :js-ffi
        'decode-body $ %{} 'CodeEntry
          :doc "|Decode an HTTP response body string into BodyValue according to content-type (ignoring charset parameters)."
          :code $ quote $ defn decode-body (content-type text)
            match content-type
              (:some raw-kind)
                let
                    media-type $ trim $ .unwrap-or
                      nth (split raw-kind |;) 0
                      , |
                  match media-type
                    |application/edn $ Result :err "|Does not handle EDN"
                    |application/cirru-edn $ match (edn:parse text)
                      (:ok value)
                        Result :ok $ assert-type value skir.schema/BodyValue
                      (:err message) (Result :err message)
                    |application/json $ match (json:parse text)
                      (:ok value)
                        Result :ok $ assert-type value skir.schema/BodyValue
                      (:err message) (Result :err message)
                    _ $ Result :ok $ assert-type text skir.schema/BodyValue
              (:none)
                Result :ok $ assert-type text skir.schema/BodyValue
          :examples $ []
          :schema $ quote $ Fn (Option String) String
            -> $ Result skir.schema/BodyValue String
          :tests $ [] $ %{} 'TestEntry (:name |decodes-content-types)
            :code $ quote $ do
              assert= (decode-body None |plain) (Result :ok |plain)
              assert=
                decode-body (Some "|text/plain; charset=utf-8") |hi
                Result :ok |hi
              assert=
                decode-body (Some "|application/json; charset=utf-8") "|{\"a\":1}"
                Result :ok $ JsonValue :object $ {}
                  |a $ JsonValue :number 1
              assert=
                decode-body (Some |application/cirru-edn) "|{} (:a 1)"
                Result :ok $ EdnValue :map $ {}
                    EdnValue :tag |a
                    EdnValue :number 1
              match
                decode-body (Some |application/json) |{bad
                (:err _) &unit
                (:ok _) (raise "|expected json parse error")
              match
                decode-body (Some |application/edn) "|{:a 1}"
                (:err msg) (assert= msg "|Does not handle EDN")
                (:ok _) (raise "|expected edn rejection")
        'delete! $ %{} 'CodeEntry
          :doc "|Unsupported legacy placeholder that raises an explicit error. Use skir.client/request! with HttpMethod :delete instead."
          :code $ quote $ defn delete! (url options cb)
            raise "|skir.client/delete! is not supported; use skir.client/request! with HttpMethod :delete"
          :examples $ []
          :schema $ quote $ Fn String Options Callback (-> Unit) (:generics Options Callback)
          :tests $ [] $ %{} 'TestEntry (:expect-trap "|not supported") (:name |raises-unsupported)
            :code $ quote $ delete! |http://127.0.0.1/ ({}) &unit
        'fetch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn fetch! (url cb)
            get! url ({}) cb
          :examples $ []
          :schema $ quote $ Fn String
            Fn skir.schema/Response $ -> Unit
            -> JsObject
        'get! $ %{} 'CodeEntry
          :doc "|Legacy HTTP GET helper backed by js-ffi.node/http-get!. The options argument is currently ignored and the returned request handle has no error listener (so ECONNREFUSED terminates Node unless handled). Prefer skir.client/request! for headers, methods, and Result-based error handling."
          :code $ quote $ defn get! (url options cb)
            node/http-get! url $ fn (res)
              node/response-body-text res $ fn (text)
                let
                    content-type $ node/response-header res |content-type
                    status-code $ .-status-code res
                  cb $ skir.schema/Response :code
                    if (js-nullish? status-code) 0 $ js-ffi.contract/expect-number |response.statusCode status-code
                    , :message
                      js-nullish->option $ .-status-message res
                      , :headers ({}) :body $ Some
                        match content-type
                          (:some kind)
                            match kind
                              |application/edn $ raise "|Does not handle EDN"
                              |application/cirru-edn $ match (edn:parse text)
                                (:ok value) (assert-type value skir.schema/BodyValue)
                                (:err message) (raise message)
                              |application/json $ match (json:parse text)
                                (:ok value) (assert-type value skir.schema/BodyValue)
                                (:err message) (raise message)
                              _ $ assert-type text skir.schema/BodyValue
                          (:none) (assert-type text skir.schema/BodyValue)
          :examples $ []
          :schema $ quote $ Fn String (Map Tag V)
            Fn skir.schema/Response $ -> Unit
            -> JsObject
            :generics V
            :features :js-ffi
        'post! $ %{} 'CodeEntry
          :doc "|Unsupported legacy placeholder that raises an explicit error. Use skir.client/request! with HttpMethod :post instead."
          :code $ quote $ defn post! (url data options cb)
            raise "|skir.client/post! is not supported; use skir.client/request! with HttpMethod :post"
          :examples $ []
          :schema $ quote $ Fn String Body Options Callback (-> Unit) (:generics Body Options Callback)
          :tests $ [] $ %{} 'TestEntry (:expect-trap "|not supported") (:name |raises-unsupported)
            :code $ quote $ post! |http://127.0.0.1/ |body ({}) &unit
        'put! $ %{} 'CodeEntry
          :doc "|Unsupported legacy placeholder that raises an explicit error. Use skir.client/request! with HttpMethod :put instead."
          :code $ quote $ defn put! (url data options cb)
            raise "|skir.client/put! is not supported; use skir.client/request! with HttpMethod :put"
          :examples $ []
          :schema $ quote $ Fn String Body Options Callback (-> Unit) (:generics Body Options Callback)
          :tests $ [] $ %{} 'TestEntry (:expect-trap "|not supported") (:name |raises-unsupported)
            :code $ quote $ put! |http://127.0.0.1/ |body ({}) &unit
        'request! $ %{} 'CodeEntry
          :doc "|Send a typed HTTP request via js-ffi.shared/fetch-request with HttpMethod, headers, and optional BodyValue. Returns Result<Response, JsError> so connection failures (such as ECONNREFUSED) and decode errors are returned instead of crashing the process."
          :code $ quote $ defn request! (url method headers body)
            fn-type $ Fn String shared/HttpMethod (Map skir.schema/HeaderName skir.schema/HeaderValue) (Option skir.schema/BodyValue)
              -> $ Result skir.schema/Response shared/JsError
              :features :js-ffi
              :async
            let
                host-headers $ shared/headers-create
                serialized-body $ match body
                  (:some value)
                    Some $ serialize-body value
                  (:none) None
              &doseq
                entry $ map-entries headers
                shared/headers-set! host-headers (key->str entry.:key) (key->str entry.:value)
              match
                calcit.js/js-await $ shared/fetch-request url method host-headers serialized-body
                (:err err) (Result :err err)
                (:ok resp)
                  match
                    calcit.js/js-await $ shared/response-text resp
                    (:err err) (Result :err err)
                    (:ok text)
                      let
                          content-type $ shared/headers-get (.-headers resp) |content-type
                        match (decode-body content-type text)
                          (:err message)
                            Result :err $ shared/JsError :kind (shared/JsErrorKind :unknown |DecodeError) :name |DecodeError :message message :stack None
                          (:ok parsed-body)
                            let
                                msg $ if
                                  = (.-status-text resp) |
                                  , None $ Some (.-status-text resp)
                              Result :ok $ skir.schema/Response :code (.-status resp) :message msg :headers ({}) :body $ Some parsed-body
          :examples $ []
          :schema $ quote $ Fn String shared/HttpMethod (Map skir.schema/HeaderName skir.schema/HeaderValue) (Option skir.schema/BodyValue)
            -> $ Result skir.schema/Response shared/JsError
            :features :js-ffi
        'serialize-body $ %{} 'CodeEntry
          :doc "|Serialize a typed BodyValue into a UTF-8 request body string."
          :code $ quote $ defn serialize-body (body)
            match body
              (String text) text
              (Tag tag) (to-lispy-string tag)
              (EdnValue value) (edn:format value)
              (JsonValue value) (json:stringify value)
          :examples $ []
          :schema $ quote $ Fn skir.schema/BodyValue (-> String)
          :tests $ [] $ %{} 'TestEntry (:name |serializes-body-variants)
            :code $ quote $ do
              assert= (serialize-body |hello) |hello
              assert= (serialize-body :ok) |:ok
              assert=
                serialize-body $ EdnValue :bool false
                , "|do false"
              assert=
                serialize-body $ JsonValue :object $ {}
                  |k $ JsonValue :number 1
                , "|{\"k\":1}"
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns skir.client
          :require (js-ffi.node :as node) (js-ffi.shared :as shared)
            skir.util :refer $ key->str
    'skir.core $ %{} 'FileEntry
      :defs $ {}
        'ReqHandlerSlotHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait ReqHandlerSlotHost
            :handler $ JsNullish $ Fn js-ffi.node/NodeRequestHost js-ffi.node/NodeServerResponseHost (-> Unit) (:features :io :js-ffi :state)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
            :names $ {} $ :handler |__skir_req_handler__
            :writable $ #{} :handler
          :schema $ quote Trait
        'create-server! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn create-server! (handler user-options) (reset-req-handler! handler)
            let
                options-map $ match user-options
                  (:some value) value
                  (:none) ({})
                port-value $ get options-map :port
                host-value $ get options-map :host
                after-start-value $ get options-map :after-start
                options $ skir.schema/ServerOptions :port
                  match port-value
                    (:some value)
                      match (try-decode-map-as value Number)
                        (:ok port) port
                        (:err _) (:port default-options)
                    (:none) (:port default-options)
                  , :host
                    match host-value
                      (:some value)
                        match (try-decode-map-as value String)
                          (:ok host) host
                          (:err _) (:host default-options)
                      (:none) (:host default-options)
                    , :after-start $ match after-start-value
                      (:none) (:after-start default-options)
                      (:some value)
                        if (fn? value)
                          unsafe-coerce value $ Fn skir.schema/ServerOptions $ -> Unit
                          :after-start default-options
              start-server! options
          :examples $ []
          :schema $ quote $ Fn
            Fn skir.schema/Request node/NodeServerResponseHost (-> R) (:features :io :js-ffi :state)
            Option $ Map Tag V
            -> node/NodeServerHost
            :generics R V
            :features :io :js-ffi :state
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |effectful-handler-contract)
            :code $ quote $ let
                *seen $ ref 0
                handler $ fn (req res)
                  fn-type $ Fn skir.schema/Request node/NodeServerResponseHost
                    -> $ Map Tag Number
                    :features :io :state
                  swap! *seen inc
                  println |handled
                  {} $ :code 200
                register $ fn ()
                  fn-type $ Fn (-> node/NodeServerHost) (:features :io :state :js-ffi)
                  reset-req-handler! handler
                  create-server! handler None
              assert= true $ fn? register
            :tags $ #{} :unit
        'create-typed-server! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn create-typed-server! (handler options) (reset-typed-req-handler! handler) (start-server! options)
          :examples $ []
          :schema $ quote $ Fn
            Fn skir.schema/Request node/NodeServerResponseHost (-> skir.schema/ResponseAction) (:features :io :js-ffi :state)
            , skir.schema/ServerOptions (-> node/NodeServerHost) (:features :io :js-ffi :state)
        'default-options $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def default-options
            skir.schema/ServerOptions :port 4000 :after-start
              fn (options)
                println $ str "|Server listening on " $ :port options
                , &unit
              , :host |0.0.0.0
          :examples $ []
          :schema $ quote skir.schema/ServerOptions
        'end-response-body! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn end-response-body! (res body)
            res .end! $ if (js-nullish? body) | $ match (try-decode-map-as body String)
              (:ok text) text
              (:err _)
                match (try-decode-map-as body Tag)
                  (:ok tag) (to-lispy-string tag)
                  (:err _)
                    match
                      try-decode-map-as body $ List EdnValue
                      (:ok items) (format-cirru-edn items)
                      (:err _)
                        match
                          try-decode-map-as body $ Map EdnValue EdnValue
                          (:ok pairs) (format-cirru-edn pairs)
                          (:err _)
                            let
                                raw $ js/JSON.stringify body
                              if (js-nullish? raw) | $ js-ffi.contract/expect-string |JSON.stringify raw
            , &unit
          :examples $ []
          :schema $ quote $ Fn node/NodeServerResponseHost Body (-> Unit) (:generics Body) (:features :js-ffi)
        'handle-request! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn handle-request! (req res handler)
            match
              try-js $ let
                  edn-req $ req->edn req
                  response $ handler edn-req res
                match
                  try-decode-map-as response $ Map Dynamic Dynamic
                  (:ok response-map) (write-response! res response-map)
                  (:err _)
                    cond
                        fn? response
                        let
                            callback-handler $ unsafe-coerce response $ Fn
                              Fn Dynamic $ -> Unit
                              -> Unit
                          callback-handler $ fn (response-data) (write-response! res response-data)
                      (shared/promise? response)
                        let
                            promise $ js-cast response 'js-ffi.shared/PromiseHost
                          promise .then! $ fn (result) (write-response! res result)
                          promise .catch! $ fn (err) (js/console.error err) (raise err)
                          , &unit
                      true $ match (try-decode-map-as response Tag)
                        (:ok tag)
                          if (= tag :effect) &unit $ do (println |Response: response) (raise "|Unknown response!")
                        (:err _)
                          do (println |Response: response) (raise "|Unknown response!")
              (:ok _) &unit
              (:err err) (write-server-error! res err)
          :examples $ []
          :schema $ quote $ Fn node/NodeRequestHost node/NodeServerResponseHost
            Fn skir.schema/Request node/NodeServerResponseHost (-> R) (:features :io :js-ffi :state)
            -> Unit
            :generics R
            :features :io :js-ffi :state
            :open :decode
        'query-params->map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn query-params->map (value)
            let
                result $ ref $ assert-type ({}) (Map String skir.schema/QueryValue)
              value .for-each! $ fn (item key _parent)
                fn-type $ Fn String String shared/UrlSearchParamsHost $ -> Unit
                swap! result assoc key $ assert-type
                  match
                    get (deref result) key
                    (:some current)
                      match current
                        (String text) ([] text item)
                        (List items) (append items item)
                    (:none) item
                  quote skir.schema/QueryValue
                , &unit
              deref result
          :examples $ []
          :schema $ quote $ Fn shared/UrlSearchParamsHost
            -> $ Map String skir.schema/QueryValue
            :features :js-ffi
        'req->edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn req->edn (req)
            let
                url $ .unwrap-or
                  js-nullish->option $ .-url req
                  , |
                method-text $ .unwrap-or
                  js-nullish->option $ .-method req
                  , |GET
                url-pieces $ split url |?
                querystring $ .unwrap-or (nth url-pieces 1) |
                query-data $ query-params->map $ shared/search-params-create querystring
              skir.schema/Request :method
                match method-text (|GET :get) (|HEAD :head) (|POST :post) (|PUT :put) (|DELETE :delete) (|CONNECT :connect) (|OPTIONS :options) (|TRACE :trace) (|PATCH :patch) (_ :get)
                , :url url :path
                  .unwrap-or (nth url-pieces 0) |
                  , :querystring querystring :query query-data :headers (.-headers req) :body None :original-request $ Some req
          :examples $ []
          :schema $ quote $ Fn node/NodeRequestHost (-> skir.schema/Request) (:features :js-ffi)
        'req-handler-slot $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn req-handler-slot ()
            let
                g js/globalThis
              if (js-present? g)
                match (try-js-cast g 'skir.core/ReqHandlerSlotHost)
                  (:some slot) slot
                  (:none)
                    let
                        slot-key |__skir_req_handler__
                      calcit.js/js-set g slot-key js/undefined
                      js-cast g 'skir.core/ReqHandlerSlotHost
                raise "|globalThis unavailable"
          :examples $ []
          :schema $ quote $ Fn (-> ReqHandlerSlotHost) (:features :js-ffi)
        'reset-req-handler! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reset-req-handler! (handler)
            calcit.js/js-set (req-handler-slot) :handler $ fn (req res)
              fn-type $ Fn node/NodeRequestHost node/NodeServerResponseHost (-> Unit) (:features :io :state :js-ffi)
              handle-request! req res handler
            , &unit
          :examples $ []
          :schema $ quote $ Fn
            Fn skir.schema/Request node/NodeServerResponseHost (-> R) (:features :io :js-ffi :state)
            -> Unit
            :generics R
            :features :io :js-ffi :state
        'reset-typed-req-handler! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reset-typed-req-handler! (handler)
            calcit.js/js-set (req-handler-slot) :handler $ fn (req res)
              fn-type $ Fn node/NodeRequestHost node/NodeServerResponseHost (-> Unit) (:features :io :state :js-ffi)
              match
                try-js $ let
                    action $ handler (req->edn req) res
                  match action
                    (skir.schema/Response response) (write-typed-response! res response)
                    (skir.schema/DeferredResponse deferred)
                        :start deferred
                        fn (response)
                          match
                            try-js $ write-typed-response! res response
                            (:ok _) &unit
                            (:err err) (write-server-error! res err)
                    (skir.schema/ResponseEffect effect) &unit
                (:ok _) &unit
                (:err err) (write-server-error! res err)
            , &unit
          :examples $ []
          :schema $ quote $ Fn
            Fn skir.schema/Request node/NodeServerResponseHost (-> skir.schema/ResponseAction) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'start-server! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn start-server! (options)
            let
                raw-server $ node/http-create-server $ fn (req res)
                  match
                    js-nullish->option $ .-handler $ req-handler-slot
                    (:some active-handler) (active-handler req res)
                    (:none)
                      write-response! res $ {} (:code 503) (:body |No-request-handler)
              node/server-listen! raw-server (:port options) (:host options)
                fn ()
                  (:after-start options) options
                  , &unit
              , raw-server
          :examples $ []
          :schema $ quote $ Fn skir.schema/ServerOptions (-> node/NodeServerHost) (:features :io :js-ffi :state)
        'write-response! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn write-response! (res edn-res)
            let
                edn-res $ match
                  try-decode-map-as edn-res $ Map Tag skir.schema/LegacyResponseValue
                  (:ok value) value
                  (:err _) (raise "|expects response map")
              calcit.js/js-set res :status-code $ match (get edn-res :code)
                (:some response-code)
                  match (try-decode-map-as response-code Number)
                    (:ok code) code
                    (:err _) 200
                (:none) 200
              calcit.js/js-set res :status-message $ match (get edn-res :message)
                (:some response-message)
                  match (try-decode-map-as response-message String)
                    (:ok message) message
                    (:err _) |OK
                (:none) |OK
              &doseq
                entry $ map-entries $ match (get edn-res :headers)
                  (:some response-headers)
                    match
                      try-decode-map-as response-headers $ Map skir.schema/HeaderName skir.schema/HeaderValue
                      (:ok headers) headers
                      (:err _) ({})
                  (:none) ({})
                res .set-header! (key->str entry.:key) (key->str entry.:value)
              match (get edn-res :body)
                (:some body) (end-response-body! res body)
                (:none) (end-response-body! res |)
              , &unit
          :examples $ []
          :schema $ quote $ Fn node/NodeServerResponseHost Input (-> Unit) (:generics Input) (:features :js-ffi)
        'write-server-error! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn write-server-error! (res err) (js/console.error err)
            when-not
              contract/expect-bool |ServerResponse.writableEnded $ js/Reflect.get res |writableEnded
              if
                contract/expect-bool |ServerResponse.headersSent $ js/Reflect.get res |headersSent
                do
                  js/Reflect.apply (js/Reflect.get res |destroy) res $ js/Array.of
                  , &unit
                do (calcit.js/js-set res :status-code 500) (calcit.js/js-set res :status-message "|Server Error")
                  res .end! $ str (to-lispy-string err) &newline &newline
            , &unit
          :examples $ []
          :schema $ quote $ Fn node/NodeServerResponseHost E (-> Unit) (:generics E) (:features :js-ffi)
        'write-typed-response! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn write-typed-response! (res response)
            calcit.js/js-set res :status-code $ :code response
            calcit.js/js-set res :status-message $ .unwrap-or (:message response) |OK
            &doseq
              entry $ map-entries $ :headers response
              let
                  name $ match entry.:key
                    (Tag key) (to-string key)
                    (String key) key
                  text $ match entry.:value
                    (Tag value) (to-string value)
                    (String value) value
                    (Number value) (str value)
                    (Bool value) (str value)
                res .set-header! name text
            end-response-body! res $ .unwrap-or (:body response) |
            , &unit
          :examples $ []
          :schema $ quote $ Fn node/NodeServerResponseHost skir.schema/Response (-> Unit) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns skir.core
          :require (js-ffi.node :as node) (js-ffi.shared :as shared)
            skir.util :refer $ key->str
            js-ffi.contract :as contract
    'skir.router $ %{} 'FileEntry
      :defs $ {}
        'MatchResult $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct MatchResult (:matches? Bool) (:contains? Bool)
            :rest $ Option $ List skir.router/RoutePart
            :data $ Map Tag String
            :result $ Option skir.router/RouteRemainder
            :message $ Option $ List String
          :examples $ []
          :schema $ quote StructDef
        'RoutePart $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum RoutePart (:literal String) (:parameter Tag)
          :examples $ []
          :schema $ quote EnumDef
        'RouteRemainder $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum RouteRemainder
            :rule $ List skir.router/RoutePart
            :path $ List String
          :examples $ []
          :schema $ quote EnumDef
        'expand-rule $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn expand-rule (rule-string)
            .map (split rule-string |/)
              fn (part)
                fn-type $ Fn String $ -> RoutePart
                if (starts-with? part |:)
                  RoutePart :parameter $ to-tag $ .slice part 1
                  RoutePart :literal part
          :examples $ []
          :schema $ quote $ Fn String
            -> $ List RoutePart
        'match-chunks $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn match-chunks (result segments rule)
            cond
                and (empty? segments) (empty? rule)
                struct-with result $ :matches? true
              (and (empty? segments) (not (empty? rule)))
                struct-with result $ :result $ Some (RouteRemainder :rule rule)
              (and (not (empty? segments)) (empty? rule))
                struct-with result (:contains? true)
                  :result $ Some $ RouteRemainder :path segments
              true $ let
                  segment $
                    first segments
                    , .unwrap
                  route-part $
                    first rule
                    , .unwrap
                match route-part
                  (:parameter key)
                    recur
                      struct-with result $ :data $ assoc (:data result) key segment
                      rest segments
                      rest rule
                  (:literal expected)
                    if (= segment expected)
                      recur result (rest segments) (rest rule)
                      struct-with result $ :message $ Some ([] segment expected)
          :examples $ []
          :schema $ quote $ Fn MatchResult (List String) (List RoutePart) (-> MatchResult)
        'match-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn match-path (real-path rule-path)
            let
                segments $ .filter (split real-path |/)
                  fn (segment)
                    not $ blank? segment
                initial $ MatchResult :matches? false :contains? false :rest None :data ({}) :result None :message None
              match-chunks initial segments $ expand-rule rule-path
          :examples $ [] $ quote (match-path |/users/42 |users/:id)
          :schema $ quote $ Fn String String (-> MatchResult)
          :tests $ []
            %{} 'TestEntry (:name |matches-parameter)
              :code $ quote $ let
                  result $ match-path |/users/42 |users/:id
                assert= true $ :matches? result
                assert= (Some |42)
                  get (:data result) :id
            %{} 'TestEntry (:name |reports-mismatch)
              :code $ quote $ let
                  result $ match-path |/users |posts
                assert= false $ :matches? result
                assert=
                  Some $ [] |users |posts
                  :message result
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns skir.router
    'skir.schema $ %{} 'FileEntry
      :defs $ {}
        'BodyValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion BodyValue String Tag EdnValue JsonValue
          :examples $ []
          :schema $ quote UnionDef
        'DeferredResponse $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct DeferredResponse
            :start $ Fn
              Fn skir.schema/Response $ -> Unit
              -> Unit
          :examples $ []
          :schema $ quote StructDef
        'HeaderName $ %{} 'CodeEntry (:doc "|Header names accepted by a typed HTTP response.")
          :code $ quote $ defunion HeaderName Tag String
          :examples $ []
          :schema $ quote UnionDef
        'HeaderValue $ %{} 'CodeEntry
          :doc "|Header values converted to text when writing a typed HTTP response."
          :code $ quote $ defunion HeaderValue skir.schema/HeaderName Number Bool
          :examples $ []
          :schema $ quote UnionDef
        'LegacyResponseValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion LegacyResponseValue String Number Bool Tag EdnValue JsonValue (Map skir.schema/HeaderName skir.schema/HeaderValue)
          :examples $ []
          :schema $ quote UnionDef
        'QueryValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion QueryValue String (List String)
          :examples $ []
          :schema $ quote UnionDef
        'Request $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Request (:method Tag) (:url String) (:path String) (:querystring String)
            :query $ Map String skir.schema/QueryValue
            :headers JsObject
            :body $ Option skir.schema/BodyValue
            :original-request $ Option js-ffi.node/NodeRequestHost
          :examples $ []
          :schema $ quote StructDef
          :tests $ [] $ %{} 'TestEntry (:name |typed-query-union-handler)
            :code $ quote $ let
                read-values $ fn (req)
                  fn-type $ Fn Request $ -> (List String)
                  match
                    get (:query req) |a
                    (:some value)
                      match value
                        (String text) ([] text)
                        (List items) items
                    (:none) ([])
              assert= true $ fn? read-values
        'Response $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Response (:code Number)
            :message $ Option String
            :headers $ Map skir.schema/HeaderName skir.schema/HeaderValue
            :body $ Option skir.schema/BodyValue
          :examples $ []
          :schema $ quote StructDef
          :tests $ [] $ %{} 'TestEntry (:name |typed-number-and-bool-headers)
            :code $ quote $ let
                response $ Response :code 200 :message None :headers
                  {} (|x-count 7) (|x-enabled true)
                  , :body None
              assert= (Some 7)
                get (:headers response) |x-count
              assert= (Some true)
                get (:headers response) |x-enabled
        'ResponseAction $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion ResponseAction skir.schema/Response skir.schema/DeferredResponse skir.schema/ResponseEffect
          :examples $ []
          :schema $ quote UnionDef
        'ResponseEffect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum ResponseEffect (:handled)
          :examples $ []
          :schema $ quote EnumDef
        'ServerOptions $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ServerOptions (:port Number)
            :after-start $ Fn skir.schema/ServerOptions $ -> Unit
            :host String
          :examples $ []
          :schema $ quote StructDef
        'request $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def request
            Request :method :get :url | :path | :querystring | :query ({}) :headers (skir.util/empty-headers) :body None :original-request None
          :examples $ []
          :schema $ quote Request
        'response $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def response
            Response :code 200 :message None :headers ({}) :body None
          :examples $ []
          :schema $ quote Response
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns skir.schema
    'skir.util $ %{} 'FileEntry
      :defs $ {}
        'clear! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn clear! () (shared/console-clear!)
            ; -> js/process .-stdout $ .write $ read-string | \033c
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi)
        'collect-body-str $ %{} 'CodeEntry
          :doc "|based on https://nodejs.org/en/docs/guides/anatomy-of-an-http-transaction"
          :code $ quote $ defn collect-body-str (request cb) (node/request-body-text request cb)
          :examples $ []
          :schema $ quote $ Fn node/NodeRequestHost
            Option $ Fn String $ -> Unit
            -> shared/PromiseHost
            :features :js-ffi
        'delay! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn delay! (duration task)
            node/set-timeout! task $ * 1000 duration
            , &unit
          :examples $ []
          :schema $ quote $ Fn Number
            Fn $ -> Unit
            -> Unit
            :features :js-ffi
        'empty-headers $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn empty-headers () (calcit.js/&js-object)
          :examples $ []
          :schema $ quote $ Fn (-> JsObject) (:features :js-ffi)
        'key->str $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn key->str (v)
            match (try-decode-map-as v Tag)
              (:ok tag) (to-string tag)
              (:err _) (str v)
          :examples $ []
          :schema $ quote $ Fn T (-> String) (:generics T)
          :tests $ [] $ %{} 'TestEntry (:name |key-conversions)
            :code $ quote $ do
              assert= |content-type $ key->str :content-type
              assert= |text/plain $ key->str |text/plain
              assert= "|([] 1 |a)" $ key->str $ [] 1 |a
              assert= "|({} (:a 1))" $ key->str $ {} (:a 1)
              assert= |42 $ key->str 42
              assert= |true $ key->str true
            :tags $ #{} :unit
        'promise-create $ %{} 'CodeEntry
          :doc "|Create a PromiseHost from a typed (resolve reject) executor."
          :code $ quote $ defn promise-create (executor) (shared/promise-create executor)
          :examples $ []
          :schema $ quote $ Fn
            Fn
              Fn T $ -> Unit
              Fn E $ -> Unit
              -> Unit
            -> shared/PromiseHost
            :generics T E
            :features :js-ffi
        'promise? $ %{} 'CodeEntry
          :doc "|based on https://stackoverflow.com/questions/27746304/how-do-i-tell-if-an-object-is-a-promise"
          :code $ quote $ defn promise? (x) (shared/promise? x)
          :examples $ []
          :schema $ quote $ Fn T (-> Bool) (:generics T) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns skir.util
          :require (js-ffi.node :as node) (js-ffi.shared :as shared)
