// Copyright (C) 2026 Toit contributors
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the tests/TESTS_LICENSE file.

import expect show *
import http
import net
import simple-config show *

import .webdriver-utils

SCHEMA ::= {
  "type": "object",
  "properties": {
    "mode": {
      "enum": ["fast", "slow"],
    },
    "count": {
      "type": "integer",
    },
    "threshold": {
      "type": "number",
    },
    "data-points": {
      "type": "array",
      "items": {
        "type": "number",
      },
    },
    "counts": {
      "type": "array",
      "items": {
        "type": "integer",
      },
    },
    "matrix": {
      "type": "array",
      "items": {
        "type": "array",
        "items": {
          "type": "number",
        },
      },
    },
    "sensors": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "offset": {
            "type": "number",
          },
        },
      },
    },
  },
}

/**
Checks that the types of the values are as in the schema.

JSON doesn't distinguish between `1` and `1.0`. The browser sends `1` in both cases.
*/
main args:
  with-test-config SCHEMA: | config/Config url/string |
    network := net.open
    client := http.Client network
    response := client.post-json --uri="$url/update" {
      "mode": "slow",
      "count": 5,
      "threshold": 3,
      "data-points": [1, 2.5, -3],
      "counts": [1, 2],
      "matrix": [[1, 2], []],
      "sensors": [{"offset": 1}, {"offset": 0.5}],
    }
    response.drain
    expect-equals 200 response.status-code
    values := config.values
    expect-equals "slow" values["mode"]
    expect (values["count"] is int)
    expect (values["threshold"] is float)
    expect-equals [1.0, 2.5, -3.0] values["data-points"]
    expect (values["data-points"].every: it is float)
    expect (values["counts"].every: it is int)
    expect (values["matrix"][0].every: it is float)
    expect (values["sensors"].every: it["offset"] is float)
    client.close
    network.close
