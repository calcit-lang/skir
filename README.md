
Skir - an over-simplified HTTP Node.js server toolkit
----

<a href="https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/skir" target="_blank" rel="noopener noreferrer">在 Calcit Viewer 中浏览源码</a>

> in Calcit-js and Node.js.

### 使用者影响

请求处理器可显式声明 IO、状态和 JS FFI 效果；服务器注册和热重载入口保留相应效果。原有纯处理器和同步、异步响应形式仍受支持。

0.0.54 配对 Calcit CLI 和 `@calcit/procs` **0.62.0-alpha.5**，使用正式 Router **0.12.29**、Respo **0.20.13** 与 JS-FFI **0.2.44**；消费者升级时需统一依赖图、重新安装依赖并生成 JS。已发布的 0.0.53 使用 Calcit 0.61.0，0.0.52 使用 Calcit 0.60.1。

新 handler 可用 `create-typed-server!` 注册，返回 `ResponseAction`。旧的 `create-server!` 与 `reset-req-handler!` 继续接收原有的 Map、回调、Promise 和 `:effect`。
`get!` 与旧版 `create-server!` 的选项 Map 改用泛型值类型，保留现有调用形态和运行时选项解析。

Query 参数值现在声明为字符串或字符串列表的 union。单次参数返回字符串，重复参数返回保持出现顺序的字符串列表。Demo 按 Router 的 Struct 字段读取路由路径。

`Request.query` 现在同样使用 `Map String QueryValue`，读取后可按 String / List String 分支处理。
手工构造 Request 的调用方需要提供字符串或字符串列表，其他自定义值不再符合类型合同。
HTTP 解码保留缺失参数、空字符串和重复参数的顺序。响应头沿用原字符串转换，响应体仍可承载 Cirru/JSON 数据。

公共 handler 接收 `Request` / Node response，可返回响应 Map、回调、Promise
或 `:effect`；通过 `create-server!` / `reset-req-handler!` 注册。
内部 `*req-handler` 保存原始 Node request/response → `Unit` 的分发适配器，
消费者应使用公共注册 API。响应和 query 的 Option 读取保留缺失/显式 nil
默认值、false 响应体及重复参数顺序。

`after-start` 接收实际 `ServerOptions` 并返回 `Unit`；Promise executor、
定时器和请求体回调也须遵守完整签名并返回 `Unit`。

### 具名响应

`ResponseAction` 允许返回 `Response`、`DeferredResponse` 或 `ResponseEffect :handled`。延迟响应的 `:start` 回调接收一个只接受 `Response` 的发送函数。已经直接写入 Node 响应时，返回 `ResponseEffect :handled`。用 `reset-typed-req-handler!` 热替换具名 handler。

具名 `Response.headers` 使用 Tag 或 String 键，值使用 String、Tag、Number 或 Bool。其他值请先转成字符串，再构造具名响应。

```cirru.no-run
skir.core/create-typed-server!
  fn (request response)
    fn-type $ Fn skir.schema/Request js-ffi.node/NodeServerResponseHost $ -> skir.schema/ResponseAction
    struct-with skir.schema/response $ :body $ Option :some (:path request)
  struct-with skir.core/default-options $ :host |127.0.0.1
```

### 原有响应接口

WIP...

```cirru.no-check
ns demo $ :require (skir.core :as skir) (skir.schema :as schema)

let
    on-request! $ fn (req-edn res)
      fn-type $ Fn skir.schema/Request js-ffi.node/NodeServerResponseHost $ -> Dynamic
      {} (:code 200) (:message |OK)
        :headers $ {} $ :Content-Type |application/cirru-edn
        :body $ {} $ :message "|Hello World!"
  ; "create server"
  skir/create-server! on-request! $ Option :none
  ; "handle on reload"
  skir/reset-req-handler! on-request!
```

Internally it's just deciding the data to respond:

```cirru.no-check
cond
    map? response
    write-response! res response
  (fn? response)
    response $ fn (response-data) (write-response! res response-data)
  (promise? response)
    .then response $ fn (result) (write-response! res result)
  (= response :effect) (comment "Done with effect")
  true $ do (println |Response: response) (raise "|Unrecognized response!")
```

### 客户端（`skir.client`）

- `skir.client/request!`：基于 `js-ffi.shared/fetch-request` 的异步类型化客户端入口，接受 `url`、`HttpMethod`（`:get` / `:post` / `:put` / `:patch` / `:delete` / `:head` / `:options`）、`Map HeaderName HeaderValue` 与 `Option BodyValue`，返回 `Result Response JsError`。连接失败（如 `ECONNREFUSED`）与 JSON/Cirru EDN 解析失败均通过 `Result :err` 返回，不会因未处理异常终止进程。
- `skir.client/get!` 与 `skir.client/fetch!`：保留旧版基于 `js-ffi.node/http-get!` 的回调入口；`get!` 的 `options` 参数当前被忽略，且返回的请求句柄不注册 `'error'` 监听。需要自定义 method、请求头或错误结果时请使用 `skir.client/request!`。
- `skir.client/post!`、`skir.client/put!`、`skir.client/delete!`：旧版占位入口不再静默返回 `&unit`，调用时会明确抛出不支持错误并提示改用 `skir.client/request!`。

### Development

使用 Node 24、Yarn 4.18.0 和 Calcit 0.58.2：

```sh
caps --strict --ci
yarn install --immutable
caps verify --toolchain
```

CI 保留全定义检查、完整 strict、原质量基线、两项附带路由测试、JS 路由和
真实回环 HTTP 测试。npm 发布等待为 60 分钟，不设置单包豁免。
README 的历史 `cirru.no-check` 示例不执行，不据此宣称示例运行验收。
这是 Node 库，没有前端 COS/CDN 部署，也不主张 native/WASM 运行支持。

### Origin

Previous work https://github.com/mvc-works/skir/ . Now channels is no longer supported.

### License

MIT
