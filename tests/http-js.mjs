import assert from "node:assert/strict";
import http from "node:http";

import { render_$x_ } from "../js-out/skir.app.main.mjs";
import * as calcit from "../js-out/calcit.core.mjs";
import { delete_$x_, post_$x_, put_$x_, request_$x_ } from "../js-out/skir.client.mjs";
import { create_server_$x_, create_typed_server_$x_, reset_typed_req_handler_$x_ } from "../js-out/skir.core.mjs";
import { DeferredResponse, Response, ResponseEffect, ServerOptions } from "../js-out/skir.schema.mjs";
import { HttpMethod } from "../js-out/js-ffi.shared.mjs";

const tags = calcit.init_tags(["port", "host", "after-start", "code", "body", "some", "none", "query"]);
let startedOptions;
const requests = [];
const waitForListening = (server) => new Promise((resolve, reject) => {
  if (server.listening) {
    resolve();
  } else {
    server.once("listening", resolve);
    server.once("error", reject);
  }
});
const options = calcit._PCT__$o__$o_(
  calcit.Option,
  tags.some,
  calcit._$n__$M_(
    tags.port,
    0,
    tags.host,
    "127.0.0.1",
    tags["after-start"],
    (options) => {
      startedOptions = options;
    },
  ),
);
const server = create_server_$x_(
  (request) => {
    requests.push(request);
    if (request.url === "/promise") {
      return Promise.resolve(calcit._$n__$M_(tags.code, 202, tags.body, "async-ok"));
    }
    return calcit._$n__$M_(tags.code, 200, tags.body, "skir-ok");
  },
  options,
);

try {
  await waitForListening(server);

  assert.equal(startedOptions.port, 0);
  assert.equal(startedOptions.host, "127.0.0.1");
  const response = await fetch(`http://127.0.0.1:${server.address().port}/smoke`, {
    signal: AbortSignal.timeout(5000),
  });
  assert.equal(response.status, 200);
  assert.equal(await response.text(), "skir-ok");
  const origin = `http://127.0.0.1:${server.address().port}`;
  for (const query of ["?a=1", "?a=1&a=3&empty="]) {
    const result = await fetch(`${origin}/smoke${query}`, {
      signal: AbortSignal.timeout(5000),
    });
    assert.equal(result.status, 200);
    assert.equal(await result.text(), "skir-ok");
  }
  const queryAt = (index) => requests[index].query;
  assert.deepEqual(
    calcit.get(queryAt(0), "a"),
    calcit._PCT__$o__$o_(calcit.Option, tags.none),
  );
  assert.equal(calcit.option_$o_unwrap(calcit.get(queryAt(1), "a")), "1");
  assert.deepEqual(
    calcit.listToArray(calcit.option_$o_unwrap(calcit.get(queryAt(2), "a"))),
    ["1", "3"],
  );
  assert.equal(calcit.option_$o_unwrap(calcit.get(queryAt(2), "empty")), "");
  const asyncResponse = await fetch(`${origin}/promise`, { signal: AbortSignal.timeout(5000) });
  assert.equal(asyncResponse.status, 202);
  assert.equal(await asyncResponse.text(), "async-ok");
  const renderDemo = (path) => render_$x_(Object.freeze({ ...requests[0], url: path }), null);
  assert.equal(renderDemo("/json").code, 200);
  for (const path of ["/", "/missing", "/home/tail"]) {
    assert.equal(renderDemo(path).code, 404);
  }
  assert.equal(
    calcit.option_$o_unwrap(renderDemo("/home/tail").body),
    "404 page for ([] (%:: 'RouteTuple :0 :home) (%:: 'RouteTuple :404 ([] |tail)))",
  );
  console.log("skir HTTP JS behavior passed");
} finally {
  if (server.listening) {
    await new Promise((resolve, reject) => {
      server.close((error) => (error ? reject(error) : resolve()));
    });
  }
}

const typedTags = calcit.init_tags(["message", "headers", "start", "handled", "path"]);
const some = (value) => calcit._PCT__$o__$o_(calcit.Option, tags.some, value);
const none = calcit._PCT__$o__$o_(calcit.Option, tags.none);
const struct = calcit._$n__PCT__$M_;
const map = calcit._$n__$M_;
const reply = (code, body, headers = map()) => struct(
  Response, tags.code, code, typedTags.message, none, typedTags.headers, headers, tags.body, some(body),
);
let typedStartedOptions;
const typedOptions = struct(
  ServerOptions, tags.port, 0, tags.host, "127.0.0.1", tags["after-start"],
  (options) => { typedStartedOptions = options; },
);
const typedServer = create_typed_server_$x_((request, response) => {
  switch (request.path) {
    case "/html":
      return render_$x_(request, response);
    case "/later":
      return struct(DeferredResponse, typedTags.start, (send) => {
        setImmediate(() => send(reply(202, "deferred")));
      });
    case "/bad-header":
      return struct(DeferredResponse, typedTags.start, (send) => {
        setImmediate(() => send(reply(200, "discarded", map("invalid header name", "value"))));
      });
    case "/effect":
      response.writeHead(201);
      response.end("written directly");
      return calcit._PCT__$o__$o_(ResponseEffect, typedTags.handled);
    case "/after-end":
      response.writeHead(201);
      response.end("already written");
      throw new Error("after end");
    case "/partial":
      response.write("partial body");
      throw new Error("after headers");
    default:
      return reply(200, false, map("x-skir", "typed", calcit.newTag("x-count"), 2, "x-enabled", false));
  }
}, typedOptions);

try {
  await waitForListening(typedServer);
  assert.equal(typedStartedOptions, typedOptions);
  const request = (path) => fetch(`http://127.0.0.1:${typedServer.address().port}${path}`, {
    signal: AbortSignal.timeout(5000),
  });
  const immediate = await request("/");
  assert.equal(immediate.status, 200);
  assert.equal(immediate.headers.get("x-skir"), "typed");
  assert.equal(immediate.headers.get("x-count"), "2");
  assert.equal(immediate.headers.get("x-enabled"), "false");
  assert.equal(await immediate.text(), "false");
  const html = await request("/html");
  assert.equal(html.status, 200);
  assert.equal(html.headers.get("content-type"), "text/html");
  assert.equal(await html.text(), "<div><h2>Heading</h2> this is HTML</div>");
  const deferred = await request("/later");
  assert.equal(deferred.status, 202);
  assert.equal(await deferred.text(), "deferred");
  const effect = await request("/effect");
  assert.equal(effect.status, 201);
  assert.equal(await effect.text(), "written directly");
  const invalidHeader = await request("/bad-header");
  assert.equal(invalidHeader.status, 500);
  await invalidHeader.text();
  const ended = await request("/after-end");
  assert.equal(ended.status, 201);
  assert.equal(await ended.text(), "already written");
  await assert.rejects(async () => (await request("/partial")).text());
  reset_typed_req_handler_$x_(() => reply(200, "after reset"));
  assert.equal(await (await request("/")).text(), "after reset");
  console.log("skir typed HTTP reply, deferred callback, manual response and handler reset passed");
} finally {
  await new Promise((resolve, reject) => {
    typedServer.close((error) => (error ? reject(error) : resolve()));
  });
}

// Client request! and unsupported legacy stubs (skir#37, skir#67)
const clientTags = calcit.init_tags(["get", "post", "put", "delete", "ok", "err", "object", "string", "number"]);
const httpMethod = (tag) => calcit._PCT__$o__$o_(HttpMethod, tag);
const received = [];
const clientTestServer = http.createServer((req, res) => {
  let rawBody = "";
  req.setEncoding("utf8");
  req.on("data", (chunk) => {
    rawBody += chunk;
  });
  req.on("end", () => {
    received.push({
      method: req.method,
      url: req.url,
      header: req.headers["x-client-test"],
      body: rawBody,
    });
    if (req.url === "/json") {
      res.writeHead(200, { "content-type": "application/json; charset=utf-8" });
      res.end(JSON.stringify({ method: req.method, echoed: rawBody }));
    } else if (req.url === "/edn") {
      res.writeHead(200, { "content-type": "application/cirru-edn" });
      res.end("{} (:ok true)");
    } else if (req.url === "/bad-json") {
      res.writeHead(200, { "content-type": "application/json" });
      res.end("{not-valid-json");
    } else {
      res.writeHead(201, { "content-type": "text/plain; charset=utf-8" });
      res.end(`${req.method}:${rawBody}`);
    }
  });
});

let closedPort;
try {
  await new Promise((resolve, reject) => {
    clientTestServer.once("error", reject);
    clientTestServer.listen(0, "127.0.0.1", resolve);
  });
  closedPort = clientTestServer.address().port;
  const origin = `http://127.0.0.1:${closedPort}`;

  const getRes = await request_$x_(`${origin}/json`, httpMethod(clientTags.get), map("x-client-test", "get-hdr"), none);
  assert.equal(getRes.tag, "ok");
  const getResp = getRes.fields[0];
  assert.equal(getResp.code, 200);
  const getBody = calcit.option_$o_unwrap(getResp.body);
  assert.equal(getBody.tag, "object");

  const postPayload = calcit._PCT__$o__$o_(
    calcit.JsonValue,
    clientTags.object,
    map("ping", calcit._PCT__$o__$o_(calcit.JsonValue, clientTags.number, 42)),
  );
  const postRes = await request_$x_(
    `${origin}/echo`,
    httpMethod(clientTags.post),
    map("x-client-test", "post-hdr"),
    some(postPayload),
  );
  assert.equal(postRes.tag, "ok");
  assert.equal(postRes.fields[0].code, 201);
  assert.equal(calcit.option_$o_unwrap(postRes.fields[0].body), 'POST:{"ping":42}');

  const putRes = await request_$x_(
    `${origin}/edn`,
    httpMethod(clientTags.put),
    map("x-client-test", "put-hdr"),
    some("put-body"),
  );
  assert.equal(putRes.tag, "ok");
  assert.equal(calcit.option_$o_unwrap(putRes.fields[0].body).tag, "map");

  const delRes = await request_$x_(
    `${origin}/echo`,
    httpMethod(clientTags.delete),
    map("x-client-test", "del-hdr"),
    none,
  );
  assert.equal(delRes.tag, "ok");
  assert.equal(calcit.option_$o_unwrap(delRes.fields[0].body), "DELETE:");

  const badJsonRes = await request_$x_(`${origin}/bad-json`, httpMethod(clientTags.get), map(), none);
  assert.equal(badJsonRes.tag, "err");

  assert.deepEqual(
    received.map((r) => [r.method, r.header, r.body]),
    [
      ["GET", "get-hdr", ""],
      ["POST", "post-hdr", '{"ping":42}'],
      ["PUT", "put-hdr", "put-body"],
      ["DELETE", "del-hdr", ""],
      ["GET", undefined, ""],
    ],
  );
} finally {
  await new Promise((resolve, reject) => {
    clientTestServer.close((error) => (error ? reject(error) : resolve()));
  });
}

// Connection failure (ECONNREFUSED) returns Result :err instead of crashing Node
const refusedRes = await request_$x_(`http://127.0.0.1:${closedPort}/`, httpMethod(clientTags.get), map(), none);
assert.equal(refusedRes.tag, "err");

// Legacy unimplemented stubs fail explicitly instead of silently returning Unit
assert.throws(() => post_$x_("http://127.0.0.1/", "body", map(), () => {}), /not supported/);
assert.throws(() => put_$x_("http://127.0.0.1/", "body", map(), () => {}), /not supported/);
assert.throws(() => delete_$x_("http://127.0.0.1/", map(), () => {}), /not supported/);
console.log("skir client request! (GET/POST/PUT/DELETE, headers, body, ECONNREFUSED) and stub errors passed");
